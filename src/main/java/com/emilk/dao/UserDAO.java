package com.emilk.dao;

import com.emilk.model.User;

/**
 * UserDAO — interface for user-related database operations.
 */
public interface UserDAO {

    /**
     * Look up a user by email address.
     * Used during login to fetch the stored BCrypt hash.
     */
    User findByEmail(String email);

    /** Find user by primary key. */
    User findById(int id);

    /** Insert a new user. Returns generated ID. */
    int save(User user);

    /** Update an existing user (all fields except password). */
    void update(User user);

    /** Update password hash for a given user. */
    void updatePassword(int userId, String hashedPassword);

    /** Soft-delete: set is_active = 0. */
    void deactivate(int userId);

    /** Return all users, ordered by full_name. */
    java.util.List<User> findAll();

    /** Return all users belonging to a specific customer. */
    java.util.List<User> findByCustomer(int customerId);
}
