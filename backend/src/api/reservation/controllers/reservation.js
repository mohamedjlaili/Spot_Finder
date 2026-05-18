'use strict';
const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::reservation.reservation', ({ strapi }) => ({
  async create(ctx) {
    const data = ctx.request.body.data || {};

    // Schema field is salle_etude (snake_case) — Strapi sanitizes to this before controller runs
    const salleId = data.salle_etude ?? null;
    const creneauId = data.creneau ?? null;

    if (!salleId || !creneauId) {
      return ctx.badRequest('salleEtude and creneau are required.');
    }

    // Check if this room is already booked for this time slot
    const existing = await strapi.db.query('api::reservation.reservation').findOne({
      where: {
        salle_etude: salleId,
        creneau: creneauId,
      },
    });

    if (existing) {
      return ctx.badRequest('This room is already booked for the selected time slot.');
    }

    // No conflict — proceed with normal creation
    return super.create(ctx);
  },
}));