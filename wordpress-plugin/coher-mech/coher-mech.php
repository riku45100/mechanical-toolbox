<?php
/**
 * Plugin Name: COHER MECH Simulator
 * Description: Embeds the COHER MECH cooling simulator via the [coher_mech] shortcode.
 * Version: 0.1.0
 * Author: FourZero
 */
if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

add_shortcode( 'coher_mech', function ( $atts ) {
	$a   = shortcode_atts( array( 'height' => '900px' ), $atts, 'coher_mech' );
	$src = plugins_url( 'app/index.html', __FILE__ );
	return sprintf(
		'<iframe src="%s" style="width:100%%;height:%s;border:0" loading="lazy" title="COHER MECH"></iframe>',
		esc_url( $src ),
		esc_attr( $a['height'] )
	);
} );
