'use strict';

/**
 * Manager Dashboard Routes
 * Path: src/api/manager-dashboard/routes/manager-dashboard.js
 *
 * All routes:
 *  - require a valid JWT (auth: true)
 *  - are guarded by the `is-manager` policy
 *  - are scoped to the authenticated manager's own data in the controller
 */

module.exports = {
  routes: [
    // ── Stats ──────────────────────────────────────────────────────
    {
      method: 'GET',
      path: '/manager-dashboard/stats',
      handler: 'api::manager-dashboard.manager-dashboard.getStats',
      config: {
        policies: ['api::manager-dashboard.is-manager'],
        middlewares: [],
      },
    },

    // ── Batiment ───────────────────────────────────────────────────
    {
      method: 'GET',
      path: '/manager-dashboard/batiment',
      handler: 'api::manager-dashboard.manager-dashboard.getBatiment',
      config: {
        policies: ['api::manager-dashboard.is-manager'],
        middlewares: [],
      },
    },
    {
      method: 'POST',
      path: '/manager-dashboard/batiment',
      handler: 'api::manager-dashboard.manager-dashboard.createBatiment',
      config: {
        policies: ['api::manager-dashboard.is-manager'],
        middlewares: [],
      },
    },
    {
      method: 'PUT',
      path: '/manager-dashboard/batiment/:id',
      handler: 'api::manager-dashboard.manager-dashboard.updateBatiment',
      config: {
        policies: ['api::manager-dashboard.is-manager'],
        middlewares: [],
      },
    },

    // ── Salles (rooms inside a batiment) ───────────────────────────
    {
      method: 'POST',
      path: '/manager-dashboard/batiment/:batimentId/salles',
      handler: 'api::manager-dashboard.manager-dashboard.createSalle',
      config: {
        policies: ['api::manager-dashboard.is-manager'],
        middlewares: [],
      },
    },
    {
      method: 'DELETE',
      path: '/manager-dashboard/salles/:id',
      handler: 'api::manager-dashboard.manager-dashboard.deleteSalle',
      config: {
        policies: ['api::manager-dashboard.is-manager'],
        middlewares: [],
      },
    },

    // ── Reservations ───────────────────────────────────────────────
    {
      method: 'GET',
      path: '/manager-dashboard/reservations',
      handler: 'api::manager-dashboard.manager-dashboard.getReservations',
      config: {
        policies: ['api::manager-dashboard.is-manager'],
        middlewares: [],
      },
    },
  ],
};
