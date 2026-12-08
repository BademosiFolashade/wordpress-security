<?php
/** Run through: wp eval-file /checks/security-checks.php */

if (!defined('ABSPATH')) {
    exit(1);
}

require_once ABSPATH . 'wp-admin/includes/plugin.php';
$failures = 0;
$checks = 0;
$check = static function ($condition, $label) use (&$failures, &$checks) {
    $checks++;
    echo ($condition ? 'PASS: ' : 'FAIL: ') . $label . PHP_EOL;
    if (!$condition) {
        $failures++;
    }
};

$check(defined('DISALLOW_FILE_EDIT') && DISALLOW_FILE_EDIT === true, 'Dashboard file editing disabled');
$check(defined('WP_DEBUG') && WP_DEBUG === false, 'WordPress debug mode disabled');
$check(defined('WP_DEBUG_DISPLAY') && WP_DEBUG_DISPLAY === false, 'Debug output disabled');
$check(!filter_var(ini_get('display_errors'), FILTER_VALIDATE_BOOLEAN), 'PHP error display disabled');
$check(is_plugin_active('two-factor/two-factor.php'), 'Two Factor plugin active');

$check(defined('WP_LAB_RELEASE') && preg_match('/^[0-9a-f]{40}$/', WP_LAB_RELEASE) === 1, 'Versioned hardening release loaded');
$headers = apply_filters('wp_headers', array(), $GLOBALS['wp']);
$check(isset($headers['X-Content-Type-Options']) && $headers['X-Content-Type-Options'] === 'nosniff', 'MIME sniffing protection configured');
$check(isset($headers['Referrer-Policy']) && $headers['Referrer-Policy'] === 'strict-origin-when-cross-origin', 'Referrer policy configured');

$editor = get_user_by('login', 'ci-editor');
$admin = get_user_by('login', 'ci-admin');
$check($editor !== false, 'Dedicated Editor account exists');
$check($admin !== false, 'Dedicated Administrator account exists');

if ($editor) {
    wp_set_current_user($editor->ID);
    $check(in_array('editor', $editor->roles, true), 'Editor assigned expected role');
    $check(current_user_can('edit_pages'), 'Editor can edit pages');
    foreach (array('create_users', 'promote_users', 'install_plugins', 'activate_plugins', 'manage_options', 'edit_users') as $capability) {
        $check(!current_user_can($capability), 'Editor cannot ' . $capability);
    }
}

if ($admin) {
    wp_set_current_user($admin->ID);
    $check(current_user_can('manage_options') && current_user_can('create_users'), 'Administrator retains management capabilities');
}
wp_set_current_user(0);

$admins = get_users(array('role' => 'administrator', 'fields' => 'ID'));
$check(count($admins) === 1, 'Exactly one Administrator in the disposable fixture');

echo sprintf('Result: %d checks; %d failures.', $checks, $failures) . PHP_EOL;
if ($failures > 0) {
    WP_CLI::halt(1);
}
