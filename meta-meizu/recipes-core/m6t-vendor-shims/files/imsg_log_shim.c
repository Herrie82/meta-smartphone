/*
 * libimsg_log.so: the logger of the Microtrust secure world's libraries, which the Halium 9 build of the M6T lacks.
 * keystore.mt6750.so wants one function of it, which passes a formatted message on to Android's log.
 */
#include <stdarg.h>

#define EXPORT __attribute__((visibility("default")))

extern int __android_log_vprint(int prio, const char *tag, const char *fmt, va_list ap);

EXPORT int imsg_log_write(int prio, const char *tag, const char *fmt, ...)
{
    va_list ap;
    int ret;

    va_start(ap, fmt);
    ret = __android_log_vprint(prio, tag, fmt, ap);
    va_end(ap);
    return ret;
}
