<?php
/**
 * Plugin Name: WordPress Security Lab Hardening
 * Description: Versioned response-header hardening for the owned staging lab.
 * Version: 1.0.0
 * Author: Afolashade Bademosi
 */
if (!defined('ABSPATH')) {
    exit;
}
define('WP_LAB_RELEASE', '__RELEASE_SHA__');
if (!defined('DISALLOW_FILE_EDIT')) {
    define('DISALLOW_FILE_EDIT', true);
}
add_filter('wp_headers', static function ($headers) {
    $headers['X-Content-Type-Options'] = 'nosniff';
    $headers['Referrer-Policy'] = 'strict-origin-when-cross-origin';
    // Traceability marker for this private, loopback staging environment.
    $headers['X-WP-Lab-Release'] = WP_LAB_RELEASE;
    return $headers;
});
