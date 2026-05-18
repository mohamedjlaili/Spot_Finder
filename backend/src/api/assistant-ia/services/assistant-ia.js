'use strict';

/**
 * assistant-ia service
 */

const { createCoreService } = require('@strapi/strapi').factories;

module.exports = createCoreService('api::assistant-ia.assistant-ia');
