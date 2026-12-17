/* eslint-disable no-undef */
// Firebase Cloud Messaging background service worker for Flutter Web.
importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyBAaNsE7deUrMzoVZB0ToRrKKvs8VxMnq4',
  authDomain: 'taskflow-86942.firebaseapp.com',
  projectId: 'taskflow-86942',
  storageBucket: 'taskflow-86942.firebasestorage.app',
  messagingSenderId: '367829985551',
  appId: '1:367829985551:web:fca897a4de524fcaf4767a',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const title = payload.notification?.title || payload.data?.title || 'New Task';
  const body =
    payload.notification?.body ||
    payload.data?.body ||
    'You have a new task notification.';

  self.registration.showNotification(title, {
    body,
    icon: '/icons/Icon-192.png',
    data: payload.data || {},
  });
});
