'use strict';

/**
 * Custom Booking Controller
 * POST /api/booking/create
 *
 * Body: { salleId, date, heureDebut, heureFin }
 *
 * Uses the DB layer directly — bypasses Strapi REST sanitization entirely.
 * Route is open (auth:false) but we verify the JWT token manually.
 */

module.exports = {
  async create(ctx) {
    try {
      // ── Manual JWT verification ───────────────────────────────────
      const authHeader = ctx.request.headers.authorization || '';
      const token = authHeader.startsWith('Bearer ')
        ? authHeader.slice(7)
        : null;

      if (!token) {
        ctx.status = 401;
        ctx.body = { success: false, error: 'Authentication required.' };
        return;
      }

      // Verify token using Strapi's JWT service
      let userId;
      try {
        const payload = await strapi
          .plugin('users-permissions')
          .service('jwt')
          .verify(token);
        userId = payload.id;
      } catch (_) {
        ctx.status = 401;
        ctx.body = { success: false, error: 'Invalid or expired token.' };
        return;
      }

      // ── Validate input ────────────────────────────────────────────
      const { salleId, date, heureDebut, heureFin } = ctx.request.body;

      if (!salleId || !date || !heureDebut || !heureFin) {
        return ctx.badRequest(
          'Missing required fields: salleId, date, heureDebut, heureFin'
        );
      }

      // ── Check salle exists ────────────────────────────────────────
      const salle = await strapi.db
        .query('api::salle-etude.salle-etude')
        .findOne({ where: { id: salleId } });

      if (!salle) {
        return ctx.badRequest(`Space with id ${salleId} not found.`);
      }

      // ── Create the creneau (time slot) ────────────────────────────
      const creneau = await strapi.db.query('api::creneau.creneau').create({
        data: {
          date,
          heureDebut,
          heureFin,
          publishedAt: new Date(),
        },
      });

      // ── Create the reservation ────────────────────────────────────
      const reservation = await strapi.db
        .query('api::reservation.reservation')
        .create({
          data: {
            salle_etude: salleId,
            creneau: creneau.id,
            statut: 'en_attente',
            dateCreation: new Date(),
            publishedAt: new Date(),
          },
        });

      strapi.log.info(
        `[booking] User ${userId} booked salle ${salleId} → reservation #${reservation.id}`
      );

      ctx.status = 201;
      ctx.body = {
        success: true,
        reservationId: reservation.id,
        creneauId: creneau.id,
        message: `Booking confirmed for ${date}, ${heureDebut} – ${heureFin}`,
      };
    } catch (err) {
      strapi.log.error('booking.create error:', err);
      ctx.status = 500;
      ctx.body = { success: false, error: err.message };
    }
  },

  async myReservations(ctx) {
    try {
      const authHeader = ctx.request.headers.authorization || '';
      const token = authHeader.startsWith('Bearer ')
        ? authHeader.slice(7)
        : null;

      if (!token) {
        ctx.status = 401;
        ctx.body = { success: false, error: 'Authentication required.' };
        return;
      }

      let userId;
      try {
        const payload = await strapi
          .plugin('users-permissions')
          .service('jwt')
          .verify(token);
        userId = payload.id;
      } catch (_) {
        ctx.status = 401;
        ctx.body = { success: false, error: 'Invalid or expired token.' };
        return;
      }

      const etudiant = await strapi.db
        .query('api::etudiant.etudiant')
        .findOne({ where: { users_permissions_user: userId } });

      if (!etudiant) {
        ctx.body = { success: true, data: [] };
        return;
      }

      const reservations = await strapi.db
        .query('api::reservation.reservation')
        .findMany({
          where: { etudiant: etudiant.id },
          populate: ['salle_etude', 'creneau'],
          orderBy: { dateCreation: 'desc' },
        });

      ctx.body = { success: true, data: reservations };
    } catch (err) {
      strapi.log.error('booking.myReservations error:', err);
      ctx.status = 500;
      ctx.body = { success: false, error: err.message };
    }
  },
};
