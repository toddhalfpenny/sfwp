<?php
/*
 * Plugin Name:       SFWP Development Plugin
 * Plugin URI:        https://example.com/plugins/the-basics/
 * Description:       Handle the basics with this plugin.
 * Version:           0.0.1
 * Requires at least: 5.2
 * Requires PHP:      7.2
 * Author:            Todd Halfpenny
 * Author URI:        https://toddhalfpenny.com/
 * License:           GPL v2 or later
 * License URI:       https://www.gnu.org/licenses/gpl-2.0.html
 * Update URI:        https://example.com/my-plugin/
 * Text Domain:       sfwpdev
 * Domain Path:       /languages
 */

 /**
  * Register the "book" custom post type
  */
function sfwpdev_setup_post_type() {
    register_post_type( 
        'sponsor', array (
            'labels' => array (
                    'name' => __ ( 'Sponsors', 'dxef' ),
                    'singular_name' => __ ( 'Sponsor', 'dxef' ),
                    'add_new' => __ ( 'Add New', 'dxef' ),
                    'add_new_item' => __ ( 'Add New Sponsor', 'dxef' ),
                    'edit_item' => __ ( 'Edit Sponsor', 'dxef' ),
                    'new_item' => __ ( 'New Sponsor', 'dxef' ),
                    'view_item' => __ ( 'View Sponsor', 'dxef' ),
                    'search_items' => __ ( 'Search Sponsors', 'dxef' ),
                    'not_found' => __ ( 'No Sponsors found', 'dxef' ),
                    'not_found_in_trash' => __ ( 'No Sponsors found in trash', 'dxef' ),
                    'menu_name' => __ ( 'Sponsors', 'dxef' ) 
            ),
            'public' => true,
            'show_ui' => true,
            'capability_type' => 'post',
            'hierarchical' => false,
            'rewrite' => true,
            'query_var' => false,
            'supports' => array (
                    'title',
                    'editor',
                    'author',
                    'thumbnail' 
            ) ,
            'show_in_rest' => true,
        )
    );

    register_taxonomy (
        'sponsor-tier', 'sponsor', array (
            'hierarchical' => true,
            'labels' => array (
                'name' => __( 'Tiers', 'dxef' ),
                'singular_name' => __( 'Tier', 'dxef' ),
                'search_items' => __( 'Search Tiers', 'dxef' ),
                'all_items' => __( 'All Tiers', 'dxef' ),
                'parent_item' => __( 'Parent Tier', 'dxef' ),
                'parent_item_colon' => __( 'Parent Tier:', 'dxef' ),
                'edit_item' => __( 'Edit Tier', 'dxef' ),
                'update_item' => __( 'Update Tier', 'dxef' ),
                'add_new_item' => __( 'Add New Tier', 'dxef' ),
                'new_item_name' => __( 'New Tier', 'dxef' ),
                'menu_name' => __( 'Tiers', 'dxef' ) 
            ),
            'query_var' => true,
            'rewrite' => true, 
            'show_in_rest' => true,
        )
    );
    
} 
add_action('init', 'sfwpdev_setup_post_type');


/**
 * Activate the plugin.
 */
function sfwpdev_activate() { 
    // Trigger our function that registers the custom post type plugin.
     sfwpdev_setup_post_type(); 
     // Clear the permalinks after the post type has been registered.
    flush_rewrite_rules(); 
}
register_activation_hook(__FILE__, 'sfwpdev_activate');