#version 300 es
precision mediump float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    float offset = 0.0004;
    float r = texture(tex, vec2(v_texcoord.x + offset, v_texcoord.y)).r;
    float g = texture(tex, v_texcoord).g;
    float b = texture(tex, vec2(v_texcoord.x - offset, v_texcoord.y)).b;
    vec3 col = vec3(r, g, b);

    float scanline = sin(gl_FragCoord.y * 1.5708) * 0.035;
    col -= scanline;

    vec2 uv = v_texcoord - 0.5;
    float vignette = 1.0 - dot(uv, uv) * 0.15;
    col *= vignette;

    fragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}
