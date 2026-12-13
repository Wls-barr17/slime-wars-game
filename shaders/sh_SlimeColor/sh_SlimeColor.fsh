//
// sh_SlimeColor - rotates the sprite's hue and applies a white flash.
// Allows 4 different characters from the red/blue sprites.
// Uses a simple rotation around the grey axis (no HSV conversion),
// which converts cleanly to HLSL on Windows.
//
varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform float u_hue;    // hue rotation in turns (0.0 - 1.0)
uniform float u_flash;  // 0 = normal, 1 = fully white

void main() {
    vec4 col = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord);

    float angle = u_hue * 6.2831853;
    float cosA = cos(angle);
    float sinA = sin(angle);
    vec3 axis = vec3(0.57735, 0.57735, 0.57735);
    vec3 rgb = col.rgb * cosA + cross(axis, col.rgb) * sinA + axis * dot(axis, col.rgb) * (1.0 - cosA);
    rgb = clamp(rgb, 0.0, 1.0);

    rgb = mix(rgb, vec3(1.0, 1.0, 1.0), u_flash);
    gl_FragColor = vec4(rgb, col.a);
}
