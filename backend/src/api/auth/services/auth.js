"use strict";
const bcrypt = require('bcrypt');

module.exports = {
    async register(ctx) {
        const { username, email, password, user_role } = ctx.request.body;

        // 1. Validation
        if (!username || !email || !password || !user_role) {
            return ctx.badRequest('MISSING_PARAMETERS');
        }

        const validRoles = ['admin', 'manager', 'etudiant'];
        if (!validRoles.includes(user_role)) {
            return ctx.badRequest('INVALID_ROLE');
        }

        // 2. Check if user already exists
        const existingUser = await strapi.db.query('plugin::users-permissions.user').findOne({ 
            where: { email } 
        });
        if (existingUser) {
            return ctx.badRequest('EMAIL_ALREADY_EXISTS');
        }

        // 3. Find the role ID
        const role = await strapi.db.query('plugin::users-permissions.role').findOne({ 
            where: { type:user_role } 
        });
        if (!role) {
            return ctx.badRequest('ROLE_NOT_FOUND_IN_DB');
        }

        // 4. Hash password and Create User
        const hashedPassword = await bcrypt.hash(password, 10);
        const newUser = await strapi.entityService.create('plugin::users-permissions.user', {
            data: {
                username,
                email,
                password: hashedPassword,
                role: role.id,
                confirmed: true,
            },
        });
        const jwt = strapi.plugin('users-permissions').service('jwt').issue({
            id: newUser.id,
        });

        return ctx.send({ message: 'User registered successfully', user: newUser, jwt });
    }
};