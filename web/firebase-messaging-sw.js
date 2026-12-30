// بيشتغل بالخلفية حتى لو التطبيق مسكّر: بيستقبل الإشعار وبيعرضه.
// اسم الملف ثابت، لأن Firebase بيدوّر عليه بهاد الاسم.
// ما بيحفظ أي ملف من التطبيق، فالتحديثات بتضل توصل فورًا.

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));

self.addEventListener('push', (event) => {
  let message = {};
  try {
    message = event.data?.json() ?? {};
  } catch {
    // رسالة مش مفهومة. لازم نعرض إشي بكل الأحوال، وإلا الآيفون بيوقف الإشعارات.
  }
  const { title = 'Momma', body = '' } = message.notification ?? {};
  event.waitUntil(
    self.registration.showNotification(title, {
      body,
      icon: '/icons/Icon-192.png',
      // نفس الطلب بيبدّل إشعاره القديم بدل ما يتكدسوا.
      tag: message.data?.orderId,
    }),
  );
});

// الضغط على الإشعار بيرجّع التطبيق المفتوح، أو بيفتحه.
self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  event.waitUntil(
    (async () => {
      const windows = await self.clients.matchAll({
        type: 'window',
        includeUncontrolled: true,
      });
      if (windows.length > 0) return windows[0].focus();
      return self.clients.openWindow('/');
    })(),
  );
});
