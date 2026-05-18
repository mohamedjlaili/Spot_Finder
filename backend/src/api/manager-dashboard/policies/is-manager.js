'use strict';

/**
 * is-manager policy
 * Path: src/api/manager-dashboard/policies/is-manager.js
 *
 * Guards all manager-dashboard routes.
 * Passes only if:
 *   1. A valid JWT is present (ctx.state.user is set by Strapi auth)
 *   2. The user's custom field user_role === 'manager'
 */
module.exports = async (policyContext, config, { strapi }) => {
  const user = policyContext.state?.user;

  if (!user) {
    policyContext.status = 401;
    policyContext.body = { error: { message: 'Authentication required.' } };
    return false;
  }

  if (user.user_role !== 'manager') {
    policyContext.status = 403;
    policyContext.body = { error: { message: 'Access restricted to managers.' } };
    return false;
  }

  return true;
};
