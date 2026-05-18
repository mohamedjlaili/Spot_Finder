'use strict';

/**
 * Home Controller — PUBLIC endpoint
 * GET /api/home/spaces
 * No authentication required.
 */

module.exports = {

  async getSpaces(ctx) {
    try {
      const baseUrl = process.env.PUBLIC_URL || 'http://localhost:1337';

      const salles = await strapi.db
        .query('api::salle-etude.salle-etude')
        .findMany({
          populate: {
            images: true,
            batiment: true,
            gestionnaire: {
              populate: ['particulier'],
            },
          },
          orderBy: { createdAt: 'desc' },
        });

      ctx.body = salles.map(s => {
        // Use salle's own images first, fall back to nothing
        const rawImages = s.images || [];
        const images = rawImages.map(img => {
          const url = img?.url || '';
          return url.startsWith('http') ? url : `${baseUrl}${url}`;
        });

        return {
          id: s.id,
          name: s.nom || '',
          type: s.equipements || "Salle d'étude",
          location: s.batiment?.adresse || s.batiment?.nom || 'Non spécifié',
          batimentName: s.batiment?.nom || '',
          latitude:  s.batiment?.latitude  ?? null,
          longitude: s.batiment?.longitude ?? null,
          capacity: s.capacite || 0,
          seatsLeft: s.capacite || 0,
          status: s.etat || 'disponible',
          prix: s.prix || 0,
          images,
          managerName: s.gestionnaire?.username || '',
          managerPhone: s.gestionnaire?.particulier?.telephone || '',
          tags: _buildTags(s),
        };
      });
    } catch (err) {
      strapi.log.error('home.getSpaces error:', err);
      ctx.status = 500;
      ctx.body = { error: { message: err.message } };
    }
  },
};

function _buildTags(salle) {
  const raw = salle.equipements || '';
  if (!raw) return ['WiFi'];
  return raw
    .split(',')
    .map(t => t.trim())
    .filter(Boolean)
    .slice(0, 4);
}
