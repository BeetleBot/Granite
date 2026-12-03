#version 300 es
precision highp float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

float hash(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

void main() {
    vec4 pix = texture(tex, v_texcoord);
    float grain = (hash(gl_FragCoord.xy) - 0.5) * 0.05;
    vec3 col = pix.rgb + grain;
    col *= vec3(1.01, 1.0, 0.98);
    fragColor = vec4(clamp(col, 0.0, 1.0), pix.a);
}
