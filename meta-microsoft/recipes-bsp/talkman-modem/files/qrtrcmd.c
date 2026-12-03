// SPDX-License-Identifier: GPL-3.0-or-later
// qrtrcmd: one raw QMI request to a modem service over QRTR, on a socket of its own (unlike the QMUX port, nothing
// is taken away from oFono).
//
//   qrtrcmd <service> <message> [<tlv type>:<hex value>]...      service decimal, the rest hex
//
// Finds the service with a QRTR lookup, prints the response TLVs ("  tlv 0xNN len L: xx xx ...") and exits with the
// QMI error code (0 = success). With QRTRCMD_IND=<seconds>, it then waits up to that long for the indication with
// the same message id (the answer of services such as PDC) and prints its TLVs after a line "indication".
#include <poll.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include <sys/socket.h>
#include <linux/qrtr.h>

static uint8_t rb[65536];
static int rn;

static long now_ms(void)
{
	struct timespec t;

	clock_gettime(CLOCK_MONOTONIC, &t);
	return t.tv_sec * 1000L + t.tv_nsec / 1000000;
}

/* Wait for a datagram until the deadline: its length, or 0 on timeout */
static int receive(int fd, long deadline)
{
	for (;;) {
		long left = deadline - now_ms();
		struct pollfd p = { fd, POLLIN, 0 };

		if (left <= 0 || poll(&p, 1, left) <= 0)
			return 0;
		rn = recv(fd, rb, sizeof(rb), 0);
		if (rn > 0)
			return rn;
	}
}

static int lookup(int svc, struct sockaddr_qrtr *to)
{
	struct sockaddr_qrtr me;
	socklen_t sl = sizeof(me);
	struct qrtr_ctrl_pkt pkt = { 0 };
	int fd = socket(AF_QIPCRTR, SOCK_DGRAM, 0);

	if (fd < 0 || getsockname(fd, (void *)&me, &sl))
		return -1;
	pkt.cmd = QRTR_TYPE_NEW_LOOKUP;
	pkt.server.service = svc;
	me.sq_port = QRTR_PORT_CTRL;
	if (sendto(fd, &pkt, sizeof(pkt), 0, (void *)&me, sizeof(me)) < 0)
		return -1;
	long deadline = now_ms() + 3000;

	while (receive(fd, deadline) >= (int)sizeof(pkt)) {
		struct qrtr_ctrl_pkt *r = (void *)rb;

		if (r->cmd != QRTR_TYPE_NEW_SERVER)
			continue;
		if (!r->server.service && !r->server.node && !r->server.port)
			break;	/* end of the lookup */
		if (r->server.service == (unsigned)svc) {
			to->sq_family = AF_QIPCRTR;
			to->sq_node = r->server.node;
			to->sq_port = r->server.port;
			close(fd);
			return 0;
		}
	}
	close(fd);
	return -1;
}

static void print_tlvs(void)
{
	int end = 7 + (rb[5] | rb[6] << 8);

	for (int p = 7; p + 3 <= rn && p + 3 <= end;) {
		int l = rb[p + 1] | rb[p + 2] << 8;

		printf("  tlv 0x%02x len %d:", rb[p], l);
		for (int i = 0; i < l && p + 3 + i < rn; i++)
			printf(" %02x", rb[p + 3 + i]);
		putchar('\n');
		p += 3 + l;
	}
}

int main(int argc, char **argv)
{
	uint8_t b[4096];
	struct sockaddr_qrtr to;
	int n = 7, svc, msg, fd, e = -1;
	uint16_t txn = getpid() & 0x7fff;

	if (argc < 3) {
		fprintf(stderr, "usage: qrtrcmd <service> <message> [<type>:<hex value>]...\n");
		return 2;
	}
	svc = strtoul(argv[1], NULL, 10);
	msg = strtoul(argv[2], NULL, 16);
	for (int i = 3; i < argc; i++) {
		const char *h = strchr(argv[i], ':');
		int len;

		if (!h || strlen(h + 1) % 2) {
			fprintf(stderr, "bad TLV %s\n", argv[i]);
			return 2;
		}
		len = strlen(h + 1) / 2;
		if (n + 3 + len > (int)sizeof(b))
			return 2;
		b[n++] = strtoul(argv[i], NULL, 16);
		b[n++] = len; b[n++] = len >> 8;
		for (int k = 0; k < len; k++) {
			unsigned v;

			sscanf(h + 1 + 2 * k, "%2x", &v);
			b[n++] = v;
		}
	}
	b[0] = 0;	/* request */
	b[1] = txn; b[2] = txn >> 8;
	b[3] = msg; b[4] = msg >> 8;
	b[5] = n - 7; b[6] = (n - 7) >> 8;

	if (lookup(svc, &to)) {
		fprintf(stderr, "service %d not found\n", svc);
		return 1;
	}
	fd = socket(AF_QIPCRTR, SOCK_DGRAM, 0);
	if (fd < 0 || sendto(fd, b, n, 0, (void *)&to, sizeof(to)) < 0) {
		perror("send");
		return 1;
	}

	long deadline = now_ms() + 30000;

	while (receive(fd, deadline) >= 7) {
		if (rb[0] != 2 || (rb[1] | rb[2] << 8) != txn)
			continue;
		print_tlvs();
		for (int p = 7; p + 3 <= rn;) {
			int l = rb[p + 1] | rb[p + 2] << 8;

			if (rb[p] == 2 && l >= 4) {
				e = rb[p + 3] ? (rb[p + 5] | rb[p + 6] << 8) : 0;
				break;
			}
			p += 3 + l;
		}
		break;
	}
	if (e < 0) {
		fprintf(stderr, "service %d message %04x: no response\n", svc, msg);
		return 1;
	}
	if (!e && getenv("QRTRCMD_IND")) {
		deadline = now_ms() + 1000L * atoi(getenv("QRTRCMD_IND"));
		while (receive(fd, deadline) >= 7) {
			if (rb[0] == 4 && (rb[3] | rb[4] << 8) == msg) {
				puts("indication");
				print_tlvs();
				break;
			}
		}
	}
	return e;
}
