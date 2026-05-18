'use strict';

/**
 * Manager Dashboard Controller
 * Path: src/api/manager-dashboard/controllers/manager-dashboard.js
 *
 * All routes are guarded by the `is-manager` policy.
 * Every query is scoped to ctx.state.user.id so a manager
 * can ONLY see/edit their own batiment(s) and reservations.
 */

module.exports = {

  // ─────────────────────────────────────────────────────────────────
  //  GET /api/manager-dashboard/stats
  //  KPI cards: today's reservations, total rooms, current occupancy
  // ─────────────────────────────────────────────────────────────────
  async getStats(ctx) {
    try {
      const managerId = ctx.state.user.id;

      // 1. Find all batiments owned by this manager
      const batiments = await strapi.db
        .query('api::batiment.batiment')
        .findMany({
          where: { manager: { id: managerId } },
          populate: ['salle_etudes'],
        });

      // 2. Collect all salle_etude IDs across manager's batiments
      const salleIds = batiments.flatMap(b =>
        (b.salle_etudes || []).map(s => s.id)
      );

      // 3. Max capacity = sum of capacite across those rooms
      const maxCapacity = salleIds.length === 0 ? 0 : (() => {
        const rooms = batiments.flatMap(b => b.salle_etudes || []);
        return rooms.reduce((acc, r) => acc + (r.capacite || 0), 0);
      })();

      // 4. Today's reservations scoped to manager's rooms
      const today = new Date();
      today.setHours(0, 0, 0, 0);

      const todayReservations = salleIds.length === 0 ? 0 :
        await strapi.db
          .query('api::reservation.reservation')
          .count({
            where: {
              salle_etude: { id: { $in: salleIds } },
              createdAt: { $gte: today },
            },
          });

      // 5. Current occupancy = confirmed (valide) reservations today
      const currentOccupancy = salleIds.length === 0 ? 0 :
        await strapi.db
          .query('api::reservation.reservation')
          .count({
            where: {
              salle_etude: { id: { $in: salleIds } },
              statut: 'valide',
              createdAt: { $gte: today },
            },
          });

      // 6. All-time totals scoped to manager
      const allReservations = salleIds.length === 0 ? [] :
        await strapi.db
          .query('api::reservation.reservation')
          .findMany({
            where: { salle_etude: { id: { $in: salleIds } } },
            select: ['statut'],
          });

      const totalReservations = allReservations.length;
      const confirmed = allReservations.filter(r => r.statut === 'valide').length;
      const pending   = allReservations.filter(r => r.statut === 'en_attente').length;
      const cancelled = allReservations.filter(r => r.statut === 'refuse').length;

      ctx.body = {
        batimentCount: batiments.length,
        totalRooms: salleIds.length,
        maxCapacity,
        todayReservations,
        currentOccupancy,
        totalReservations,
        confirmed,
        pending,
        cancelled,
        confirmedRate: totalReservations > 0
          ? Math.round((confirmed / totalReservations) * 100) : 0,
        pendingRate: totalReservations > 0
          ? Math.round((pending / totalReservations) * 100) : 0,
        cancelledRate: totalReservations > 0
          ? Math.round((cancelled / totalReservations) * 100) : 0,
      };
    } catch (err) {
      ctx.status = 500;
      ctx.body = { error: { message: err.message } };
    }
  },

  // ─────────────────────────────────────────────────────────────────
  //  GET /api/manager-dashboard/batiment
  //  Fetch the batiment(s) owned by the current manager
  // ─────────────────────────────────────────────────────────────────
  async getBatiment(ctx) {
    try {
      const managerId = ctx.state.user.id;

      const batiments = await strapi.db
        .query('api::batiment.batiment')
        .findMany({
          where: { manager: { id: managerId } },
          populate: {
            images: true,
            salle_etudes: { select: ['id', 'nom', 'capacite', 'etat'] },
          },
        });

      ctx.body = batiments.map(b => ({
        id: b.id,
        nom: b.nom || '',
        adresse: b.adresse || '',
        description: b.description || '',
        latitude: b.latitude ?? null,
        longitude: b.longitude ?? null,
        images: (b.images || []).map(img => ({
          id: img.id,
          url: img.url || '',
          name: img.name || '',
        })),
        salles: (b.salle_etudes || []).map(s => ({
          id: s.id,
          nom: s.nom || '',
          capacite: s.capacite || 0,
          etat: s.etat || 'disponible',
        })),
      }));
    } catch (err) {
      ctx.status = 500;
      ctx.body = { error: { message: err.message } };
    }
  },

  // ─────────────────────────────────────────────────────────────────
  //  POST /api/manager-dashboard/batiment
  //  Create a new batiment owned by the current manager
  // ─────────────────────────────────────────────────────────────────
  async createBatiment(ctx) {
    try {
      const managerId = ctx.state.user.id;
      const { nom, adresse, description, latitude, longitude } = ctx.request.body;

      if (!nom || !adresse) {
        ctx.status = 400;
        ctx.body = { error: { message: 'Nom et adresse sont requis.' } };
        return;
      }

      const createData = {
        nom,
        adresse,
        description: description || '',
        manager: managerId,
        ...(latitude  != null && latitude  !== '' && { latitude:  parseFloat(latitude)  }),
        ...(longitude != null && longitude !== '' && { longitude: parseFloat(longitude) }),
      };

      const newBatiment = await strapi.db
        .query('api::batiment.batiment')
        .create({
          data: createData,
          populate: { images: true },
        });

      ctx.body = {
        id: newBatiment.id,
        nom: newBatiment.nom || '',
        adresse: newBatiment.adresse || '',
        description: newBatiment.description || '',
        latitude: newBatiment.latitude ?? null,
        longitude: newBatiment.longitude ?? null,
        images: [],
        salles: [],
      };
    } catch (err) {
      ctx.status = 500;
      ctx.body = { error: { message: err.message } };
    }
  },

  // ─────────────────────────────────────────────────────────────────
  //  PUT /api/manager-dashboard/batiment/:id
  //  Update batiment nom / adresse / description
  //  Image uploads are handled via Strapi's Upload plugin endpoint
  //  POST /api/upload — the Flutter client attaches files directly.
  // ─────────────────────────────────────────────────────────────────
  async updateBatiment(ctx) {
    const { id } = ctx.params;
    const managerId = ctx.state.user.id;

    // Ownership check — manager can only update their own batiment
    const existing = await strapi.db
      .query('api::batiment.batiment')
      .findOne({
        where: { id: parseInt(id), manager: { id: managerId } },
      });

    if (!existing) {
      ctx.status = 403;
      ctx.body = { error: { message: 'Bâtiment not found or access denied.' } };
      return;
    }

    try {
      const { nom, adresse, description, latitude, longitude } = ctx.request.body;

      const updated = await strapi.db
        .query('api::batiment.batiment')
        .update({
          where: { id: parseInt(id) },
          data: {
            ...(nom         !== undefined && { nom }),
            ...(adresse     !== undefined && { adresse }),
            ...(description !== undefined && { description }),
            ...(latitude    !== undefined && { latitude:  latitude  === '' ? null : parseFloat(latitude) }),
            ...(longitude   !== undefined && { longitude: longitude === '' ? null : parseFloat(longitude) }),
          },
          populate: { images: true },
        });

      ctx.body = {
        id: updated.id,
        nom: updated.nom || '',
        adresse: updated.adresse || '',
        description: updated.description || '',
        latitude: updated.latitude ?? null,
        longitude: updated.longitude ?? null,
        images: (updated.images || []).map(img => ({
          id: img.id,
          url: img.url || '',
          name: img.name || '',
        })),
      };
    } catch (err) {
      ctx.status = 500;
      ctx.body = { error: { message: err.message } };
    }
  },

  // ─────────────────────────────────────────────────────────────────
  //  POST /api/manager-dashboard/batiment/:batimentId/salles
  //  Create a new salle_etude inside a batiment owned by this manager.
  //  Body: { nom, capacite, equipements?, prix? }
  // ─────────────────────────────────────────────────────────────────
  async createSalle(ctx) {
    const { batimentId } = ctx.params;
    const managerId = ctx.state.user.id;

    // Support multipart (with photos) and JSON (without photos)
    const contentType = ctx.request.headers['content-type'] || '';
    let nom, capacite, equipements, prix;
    let uploadedFileIds = [];

    if (contentType.includes('multipart/form-data')) {
      const body = ctx.request.body;
      nom        = body.nom;
      capacite   = body.capacite;
      equipements = body.equipements;
      prix       = body.prix;

      const files = ctx.request.files?.files;
      if (files) {
        const fileArray = Array.isArray(files) ? files : [files];
        for (const file of fileArray) {
          const filePath = file.filepath || file.path;
          const fileName = file.originalFilename || file.name || 'upload';
          const mimeType = file.mimetype || file.type || 'application/octet-stream';
          if (!filePath) continue;
          const uploaded = await strapi
            .plugin('upload')
            .service('upload')
            .upload({
              data: {},
              files: { path: filePath, name: fileName, type: mimeType, size: file.size },
            });
          uploadedFileIds.push(...uploaded.map(f => f.id));
        }
      }
    } else {
      ({ nom, capacite, equipements, prix } = ctx.request.body);
    }

    if (!nom) {
      ctx.status = 400;
      ctx.body = { error: { message: 'Le nom est requis.' } };
      return;
    }

    // Ownership check
    const batiment = await strapi.db
      .query('api::batiment.batiment')
      .findOne({ where: { id: parseInt(batimentId), manager: { id: managerId } } });

    if (!batiment) {
      ctx.status = 403;
      ctx.body = { error: { message: 'Bâtiment introuvable ou accès refusé.' } };
      return;
    }

    try {
      const createData = {
        nom,
        capacite: parseInt(capacite) || 0,
        equipements: equipements || 'WiFi',
        prix: parseFloat(prix) || 0,
        etat: 'disponible',
        batiment: parseInt(batimentId),
        gestionnaire: managerId,
      };
      if (uploadedFileIds.length > 0) {
        createData.images = uploadedFileIds;
      }

      const newSalle = await strapi.db
        .query('api::salle-etude.salle-etude')
        .create({ data: createData });

      ctx.body = {
        id: newSalle.id,
        nom: newSalle.nom || '',
        capacite: newSalle.capacite || 0,
        etat: newSalle.etat || 'disponible',
        prix: newSalle.prix || 0,
        equipements: newSalle.equipements || '',
      };
    } catch (err) {
      ctx.status = 500;
      ctx.body = { error: { message: err.message } };
    }
  },

  // ─────────────────────────────────────────────────────────────────
  //  DELETE /api/manager-dashboard/salles/:id
  //  Delete a salle_etude that belongs to this manager's batiment
  // ─────────────────────────────────────────────────────────────────
  async deleteSalle(ctx) {
    const { id } = ctx.params;
    const managerId = ctx.state.user.id;

    try {
      // Verify ownership through batiment
      const salle = await strapi.db
        .query('api::salle-etude.salle-etude')
        .findOne({
          where: { id: parseInt(id) },
          populate: { batiment: { populate: ['manager'] } },
        });

      if (!salle || salle.batiment?.manager?.id !== managerId) {
        ctx.status = 403;
        ctx.body = { error: { message: 'Salle introuvable ou accès refusé.' } };
        return;
      }

      // Block deletion if there are pending reservations
      const pendingCount = await strapi.db
        .query('api::reservation.reservation')
        .count({ where: { salle_etude: { id: parseInt(id) }, statut: 'en_attente' } });

      if (pendingCount > 0) {
        ctx.status = 400;
        ctx.body = { error: { message: `Impossible: ${pendingCount} réservation(s) en attente.` } };
        return;
      }

      await strapi.db
        .query('api::salle-etude.salle-etude')
        .delete({ where: { id: parseInt(id) } });

      ctx.body = { success: true };
    } catch (err) {
      ctx.status = 500;
      ctx.body = { error: { message: err.message } };
    }
  },

  // ─────────────────────────────────────────────────────────────────
  //  GET /api/manager-dashboard/reservations
  //  Reservations scoped to manager's salle_etudes
  // ─────────────────────────────────────────────────────────────────
  async getReservations(ctx) {
    try {
      const managerId = ctx.state.user.id;

      // Get all salle IDs under this manager's batiments
      const batiments = await strapi.db
        .query('api::batiment.batiment')
        .findMany({
          where: { manager: { id: managerId } },
          populate: ['salle_etudes'],
        });

      const salleIds = batiments.flatMap(b =>
        (b.salle_etudes || []).map(s => s.id)
      );

      if (salleIds.length === 0) {
        ctx.body = [];
        return;
      }

      const reservations = await strapi.db
        .query('api::reservation.reservation')
        .findMany({
          where: { salle_etude: { id: { $in: salleIds } } },
          populate: {
            etudiant: { populate: ['users_permissions_user'] },
            salle_etude: true,
            creneau: true,
          },
          orderBy: { createdAt: 'desc' },
        });

      const statusMap = {
        valide:     'Confirmée',
        en_attente: 'En attente',
        refuse:     'Annulée',
      };

      ctx.body = reservations.map(r => {
        const user = r.etudiant?.users_permissions_user;
        const date = r.createdAt
          ? new Date(r.createdAt).toLocaleDateString('fr-FR')
          : '-';
        const time = r.creneau
          ? `${r.creneau.heureDebut || ''} – ${r.creneau.heureFin || ''}`
          : '-';

        return {
          id: r.id,
          userName:  user?.username || 'Inconnu',
          userEmail: user?.email    || '',
          space:     r.salle_etude?.nom || 'Inconnu',
          batiment:  batiments.find(b =>
            (b.salle_etudes || []).some(s => s.id === r.salle_etude?.id)
          )?.nom || '',
          date,
          time,
          status:    statusMap[r.statut] || r.statut || 'En attente',
          rawStatus: r.statut || '',
          commentaire: r.commentaire || '',
        };
      });
    } catch (err) {
      ctx.status = 500;
      ctx.body = { error: { message: err.message } };
    }
  },
};
