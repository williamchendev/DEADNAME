/// @function spherical_triangle_area(tri_ax, tri_ay, tri_az, tri_bx, tri_by, tri_bz, tri_cx, tri_cy, tri_cz, sphere_radius);
/// @description Using the given three spherical vectors, each representing the vertices of a spherical triangle, and the radius of the sphere the spherical triangle exists on, this function returns the area of that given spherical triangle.
/// @param {real} tri_ax The Triangle's First Vertex X Value as a Vector in 3D Local Space from a Sphere's Origin.
/// @param {real} tri_ay The Triangle's First Vertex Y Value as a Vector in 3D Local Space from a Sphere's Origin.
/// @param {real} tri_az The Triangle's First Vertex Z Value as a Vector in 3D Local Space from a Sphere's Origin.
/// @param {real} tri_bx The Triangle's Second Vertex X Value as a Vector in 3D Local Space from a Sphere's Origin.
/// @param {real} tri_by The Triangle's Second Vertex Y Value as a Vector in 3D Local Space from a Sphere's Origin.
/// @param {real} tri_bz The Triangle's Second Vertex Z Value as a Vector in 3D Local Space from a Sphere's Origin.
/// @param {real} tri_cx The Triangle's Third Vertex X Value as a Vector in 3D Local Space from a Sphere's Origin.
/// @param {real} tri_cy The Triangle's Third Vertex Y Value as a Vector in 3D Local Space from a Sphere's Origin.
/// @param {real} tri_cz The Triangle's Third Vertex Z Value as a Vector in 3D Local Space from a Sphere's Origin.
/// @return {real} Returns the area of the given spherical triangle
function spherical_triangle_area(tri_ax, tri_ay, tri_az, tri_bx, tri_by, tri_bz, tri_cx, tri_cy, tri_cz, sphere_radius) 
{
	// Calculate the Magnitude of each of the Triangle Vertex Spherical Vectors
	var temp_a_magnitude = sqrt(dot_product_3d(tri_ax, tri_ay, tri_az, tri_ax, tri_ay, tri_az));
	var temp_b_magnitude = sqrt(dot_product_3d(tri_bx, tri_by, tri_bz, tri_bx, tri_by, tri_bz));
	var temp_c_magnitude = sqrt(dot_product_3d(tri_cx, tri_cy, tri_cz, tri_cx, tri_cy, tri_cz));
	
	// Normalize the Triangle Vertex Spherical Vectors
	var temp_ax = tri_ax / temp_a_magnitude;
	var temp_ay = tri_ay / temp_a_magnitude;
	var temp_az = tri_az / temp_a_magnitude;
	
	var temp_bx = tri_bx / temp_b_magnitude;
	var temp_by = tri_by / temp_b_magnitude;
	var temp_bz = tri_bz / temp_b_magnitude;
	
	var temp_cx = tri_cx / temp_c_magnitude;
	var temp_cy = tri_cy / temp_c_magnitude;
	var temp_cz = tri_cz / temp_c_magnitude;
	
	// Calculate the Interior Angle of the first Triangle Vertex
	var temp_alpha_na_cross_x = temp_ay * temp_bz - temp_az * temp_by;
	var temp_alpha_na_cross_y = temp_az * temp_bx - temp_ax * temp_bz;
	var temp_alpha_na_cross_z = temp_ax * temp_by - temp_ay * temp_bx;
	
	var temp_alpha_nb_cross_x = temp_ay * temp_cz - temp_az * temp_cy;
	var temp_alpha_nb_cross_y = temp_az * temp_cx - temp_ax * temp_cz;
	var temp_alpha_nb_cross_z = temp_ax * temp_cy - temp_ay * temp_cx;
	
	var temp_alpha_na_magnitude = sqrt(dot_product_3d(temp_alpha_na_cross_x, temp_alpha_na_cross_y, temp_alpha_na_cross_z, temp_alpha_na_cross_x, temp_alpha_na_cross_y, temp_alpha_na_cross_z));
	var temp_alpha_nb_magnitude = sqrt(dot_product_3d(temp_alpha_nb_cross_x, temp_alpha_nb_cross_y, temp_alpha_nb_cross_z, temp_alpha_nb_cross_x, temp_alpha_nb_cross_y, temp_alpha_nb_cross_z));
	var temp_alpha_cos_angle = clamp(dot_product_3d(temp_alpha_na_cross_x, temp_alpha_na_cross_y, temp_alpha_na_cross_z, temp_alpha_nb_cross_x, temp_alpha_nb_cross_y, temp_alpha_nb_cross_z) / (temp_alpha_na_magnitude * temp_alpha_nb_magnitude), -1, 1);
	
	var temp_alpha_angle = arccos(temp_alpha_cos_angle);
	
	// Calculate the Interior Angle of the second Triangle Vertex
	var temp_beta_na_cross_x = temp_by * temp_cz - temp_bz * temp_cy;
	var temp_beta_na_cross_y = temp_bz * temp_cx - temp_bx * temp_cz;
	var temp_beta_na_cross_z = temp_bx * temp_cy - temp_by * temp_cx;
	
	var temp_beta_nb_cross_x = temp_by * temp_az - temp_bz * temp_ay;
	var temp_beta_nb_cross_y = temp_bz * temp_ax - temp_bx * temp_az;
	var temp_beta_nb_cross_z = temp_bx * temp_ay - temp_by * temp_ax;
	
	var temp_beta_na_magnitude = sqrt(dot_product_3d(temp_beta_na_cross_x, temp_beta_na_cross_y, temp_beta_na_cross_z, temp_beta_na_cross_x, temp_beta_na_cross_y, temp_beta_na_cross_z));
	var temp_beta_nb_magnitude = sqrt(dot_product_3d(temp_beta_nb_cross_x, temp_beta_nb_cross_y, temp_beta_nb_cross_z, temp_beta_nb_cross_x, temp_beta_nb_cross_y, temp_beta_nb_cross_z));
    var temp_beta_cos_angle = clamp(dot_product_3d(temp_beta_na_cross_x, temp_beta_na_cross_y, temp_beta_na_cross_z, temp_beta_nb_cross_x, temp_beta_nb_cross_y, temp_beta_nb_cross_z) / (temp_beta_na_magnitude * temp_beta_nb_magnitude), -1, 1);
    
    var temp_beta_angle = arccos(temp_beta_cos_angle);
	
	// Calculate the Interior Angle of the third Triangle Vertex
	var temp_gamma_na_cross_x = temp_cy * temp_az - temp_cz * temp_ay;
	var temp_gamma_na_cross_y = temp_cz * temp_ax - temp_cx * temp_az;
	var temp_gamma_na_cross_z = temp_cx * temp_ay - temp_cy * temp_ax;
	
	var temp_gamma_nb_cross_x = temp_cy * temp_bz - temp_cz * temp_by;
	var temp_gamma_nb_cross_y = temp_cz * temp_bx - temp_cx * temp_bz;
	var temp_gamma_nb_cross_z = temp_cx * temp_by - temp_cy * temp_bx;
	
	var temp_gamma_na_magnitude = sqrt(dot_product_3d(temp_gamma_na_cross_x, temp_gamma_na_cross_y, temp_gamma_na_cross_z, temp_gamma_na_cross_x, temp_gamma_na_cross_y, temp_gamma_na_cross_z));
	var temp_gamma_nb_magnitude = sqrt(dot_product_3d(temp_gamma_nb_cross_x, temp_gamma_nb_cross_y, temp_gamma_nb_cross_z, temp_gamma_nb_cross_x, temp_gamma_nb_cross_y, temp_gamma_nb_cross_z));
    var temp_gamma_cos_angle = clamp(dot_product_3d(temp_gamma_na_cross_x, temp_gamma_na_cross_y, temp_gamma_na_cross_z, temp_gamma_nb_cross_x, temp_gamma_nb_cross_y, temp_gamma_nb_cross_z) / (temp_gamma_na_magnitude * temp_gamma_nb_magnitude), -1, 1);
    
    var temp_gamma_angle = arccos(temp_gamma_cos_angle);
    
    // Calculate the Spherical Excess and the Spherical Triangle's Area
	var temp_spherical_excess = temp_alpha_angle + temp_beta_angle + temp_gamma_angle - pi;
	var temp_area = sphere_radius * sphere_radius * temp_spherical_excess;
	
	// Return the Area Value
	return temp_area;
}

