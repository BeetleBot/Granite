#version 300 es
precision mediump float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec4 pix = texture(tex, v_texcoord);
    pix.r *= 1.05;
    pix.g *= 0.90;
    pix.b *= 0.72;
    fragColor = clamp(pix, 0.0, 1.0);
}
