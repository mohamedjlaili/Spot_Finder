'use strict';

/**
 * Home Routes — all public (no JWT required)
 * Path: src/api/home/routes/home.js
 */

module.exports = {
  routes: [
    {
      method: 'GET',
      path: '/home/spaces',
      handler: 'home.getSpaces',
      config: {
        auth: false,   // ← public: no JWT needed for the home screen
        policies: [],
        middlewares: [],
      },
    },
  ],
};
