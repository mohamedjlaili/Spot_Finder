'use strict';

module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/booking/create',
      handler: 'booking.create',
      config: {
        auth: false, // JWT is verified manually in the controller
        policies: [],
      },
    },
    {
      method: 'GET',
      path: '/booking/my-reservations',
      handler: 'booking.myReservations',
      config: {
        auth: false, // JWT is verified manually in the controller
        policies: [],
        middlewares: [],
      },
    },
  ],
};
