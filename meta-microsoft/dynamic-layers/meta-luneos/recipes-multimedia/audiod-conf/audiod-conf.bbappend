# talkman: the msm8994 card's capture front-end (MultiMedia2, fed by SLIMBUS_0_TX from the WCD9330 bottom mic) is
# PCM device 2; device 0 is playback-only, so the stock alsa config's pcm_input on deviceID 0 never loads and every
# recording stream stays on its null source. Same as audiod_internal_device_loading_alsa.json otherwise.
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI:talkman = "file://audiod_internal_device_loading_talkman.json"
AUDIOD_DEVICE_CONFIG:talkman = "audiod_internal_device_loading_talkman.json"
