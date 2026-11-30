vec4 border(vec2 uv) {
    vec4 native = umbriel_sample(uv);
    if (native.a <= 0.0) return native;

    vec2 p = uv - 0.5;
    float speed = 0.15;
    float repeats = 3.0; // Repete a bandeira 3x ao redor da janela

    float angle = fract((atan(p.y, p.x) / 6.2831853) * repeats + umbriel_time * speed);

    vec3 c1 = vec3(0.835, 0.176, 0.000); // #D52D00
    vec3 c2 = vec3(1.000, 0.604, 0.337); // #FF9A56
    vec3 c3 = vec3(1.000, 1.000, 1.000); // #FFFFFF
    vec3 c4 = vec3(0.827, 0.384, 0.643); // #D362A4
    vec3 c5 = vec3(0.639, 0.008, 0.384); // #A30262

    float t = angle * 5.0;
    vec3 col;
    if (t < 1.0) {
        col = mix(c1, c2, smoothstep(0.0, 1.0, fract(t)));
    } else if (t < 2.0) {
        col = mix(c2, c3, smoothstep(0.0, 1.0, fract(t)));
    } else if (t < 3.0) {
        col = mix(c3, c4, smoothstep(0.0, 1.0, fract(t)));
    } else if (t < 4.0) {
        col = mix(c4, c5, smoothstep(0.0, 1.0, fract(t)));
    } else {
        col = mix(c5, c1, smoothstep(0.0, 1.0, fract(t)));
    }

    // Corrige o branco nos cantos arredondados (alpha pré-multiplicado)
    return vec4(col * native.a, native.a);
}
