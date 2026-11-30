vec4 border(vec2 uv) {
    vec4 native = umbriel_sample(uv);
    if (native.a <= 0.0) return native;

    vec2 p = uv - 0.5;
    float speed = 0.25;
    float repeats = 3.0; // Repete a bandeira 3x ao redor da janela

    float angle = fract((atan(p.y, p.x) / 6.2831853) * repeats + umbriel_time * speed);

    vec3 blue  = vec3(0.357, 0.808, 0.980); // #5BCEFA
    vec3 pink  = vec3(0.961, 0.663, 0.722); // #F5A9B8
    vec3 white = vec3(1.000, 1.000, 1.000); // #FFFFFF

    float t = angle * 4.0;
    vec3 col;
    if (t < 1.0) {
        col = mix(blue, pink, smoothstep(0.0, 1.0, fract(t)));
    } else if (t < 2.0) {
        col = mix(pink, white, smoothstep(0.0, 1.0, fract(t)));
    } else if (t < 3.0) {
        col = mix(white, pink, smoothstep(0.0, 1.0, fract(t)));
    } else {
        col = mix(pink, blue, smoothstep(0.0, 1.0, fract(t)));
    }

    // Corrige o branco nos cantos arredondados (alpha pré-multiplicado)
    return vec4(col * native.a, native.a);
}
