const defaultStreams = [
  {
    id: 'default-main',
    label: 'Main Stream',
    url: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
    type: 'm3u8',
    quality: 'HD',
    referer: null,
    userAgent: null,
    isAvailable: true,
    priority: 1
  },
  {
    id: 'default-backup',
    label: 'Backup Stream',
    url: 'https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8',
    type: 'm3u8',
    quality: 'HD',
    referer: null,
    userAgent: null,
    isAvailable: true,
    priority: 2
  },
  {
    id: 'default-embed',
    label: 'Embed Stream',
    url: 'https://www.youtube.com/embed/M7lc1UVf-VE?autoplay=1&playsinline=1',
    type: 'embed',
    quality: 'SD',
    referer: null,
    userAgent: null,
    isAvailable: true,
    priority: 3
  }
];

module.exports = { defaultStreams };
