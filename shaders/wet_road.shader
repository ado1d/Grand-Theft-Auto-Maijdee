shader_type spatial;
render_mode cull_disabled, shadows_enabled, use_vertex_specular;

uniform vec4 albedo : hint_color = vec4(0.15, 0.15, 0.18, 1.0);
uniform float roughness : hint_range(0, 1) = 0.3;
uniform float metallic : hint_range(0, 1) = 0.1;
uniform float wetness : hint_range(0, 1) = 0.0;
uniform float reflection_strength : hint_range(0, 2) = 1.0;

void fragment() {
    ALBEDO = albedo.rgb;
    ALPHA = albedo.a;
    
    // Wetness reduces roughness (more reflective when wet)
    float effective_roughness = mix(roughness, roughness * 0.3, wetness);
    ROUGHNESS = effective_roughness;
    METALLIC = metallic;
    
    // Specular reflection intensity increases with wetness
    SPECULAR = reflection_strength * wetness;
    
    // Rim light for wet road edges
    float rim = 1.0 - max(dot(NORMAL, VIEW), 0.0);
    rim = pow(rim, 3.0);
    ALBEDO += vec3(0.1, 0.15, 0.2) * rim * wetness * 0.5;
}

void vertex() {
    // Vertex animation for subtle water ripple on wet roads
    if (wetness > 0.01) {
        float wave = sin(TIME * 2.0 + VERTEX.x * 0.5) * cos(TIME * 1.5 + VERTEX.z * 0.5);
        VERTEX.y += wave * 0.02 * wetness;
    }
}
