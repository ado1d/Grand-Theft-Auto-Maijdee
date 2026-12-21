shader_type spatial;
render_mode cull_disabled, shadows_enabled;

uniform vec4 albedo : hint_color = vec4(0.15, 0.15, 0.18, 1.0);
uniform float roughness : hint_range(0, 1) = 0.9;
uniform float metallic : hint_range(0, 1) = 0.0;
uniform bool wet : bool = false;

void fragment() {
    ALBEDO = albedo.rgb;
    ALPHA = albedo.a;
    ROUGHNESS = wet ? 0.4 : roughness;
    METALLIC = wet ? 0.2 : metallic;
    
    if (wet) {
        SPECULAR = 0.8;
    }
}
