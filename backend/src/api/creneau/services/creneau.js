'use strict';

/**
 * creneau service
 */

const { createCoreService } = require('@strapi/strapi').factories;

module.exports = createCoreService('api::creneau.creneau');
