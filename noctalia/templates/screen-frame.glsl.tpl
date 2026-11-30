// Moldura da tela do Umbriel com efeito de vidro (desfoque + cor de superfície),
// para combinar com a barra e o dock do Noctalia.
// O Noctalia lê ESTE arquivo (.tpl), troca as marcações de cor pelos valores do tema e
// grava o resultado em ~/.config/umbriel/shaders/screen-frame.glsl.
// Não edite o .glsl gerado: ele é sobrescrito a cada troca de wallpaper.

float roundedBoxSDF(vec2 centerPos, vec2 size, float radius) {
    return length(max(abs(centerPos) - size + radius, 0.0)) - radius;
}

// Desfoque gaussiano aproximado do que já está na tela ao redor de uv.
// radiusPx = alcance do desfoque em pixels lógicos; res = tamanho da tela.
vec3 blurredScreen(vec2 uv, vec2 res, float radiusPx) {
    vec3 sum = vec3(0.0);
    float total = 0.0;
    for (int i = -3; i <= 3; i++) {
        for (int j = -3; j <= 3; j++) {
            vec2 o = vec2(float(i), float(j));
            float w = exp(-dot(o, o) / 6.0);
            vec2 suv = clamp(uv + o * (radiusPx / 3.0) / res, 0.0, 1.0);
            sum += umbriel_sample(suv).rgb * w;
            total += w;
        }
    }
    return sum / total;
}

vec4 screen(vec2 uv) {
    vec4 base = umbriel_sample(uv);

    // Tamanho real da tela em pixels lógicos (serve para qualquer monitor)
    vec2 res = umbriel_size;

    // ---- Ajustes ----
    float thickness = 6.0;    // espessura da moldura. Use o MESMO valor em margin_edge da barra e do dock
    float innerRadius = 16.0; // arredondamento do canto interno
    float frameAlpha = 0.70;  // igual à background_opacity da barra e do dock
    float blurRadius = 12.0;  // alcance do desfoque; compare com a barra e ajuste (0 desliga)
    // -----------------

    // Cor da moldura. Se a barra/dock parecer de outra cor, troque "surface"
    // por "surface_container" (ou "surface_container_high") nas três linhas.
    vec3 frameColor = vec3(
        float({{ colors.surface.default.red }}) / 255.0,
        float({{ colors.surface.default.green }}) / 255.0,
        float({{ colors.surface.default.blue }}) / 255.0
    );

    vec2 pos = (uv - 0.5) * res;
    vec2 halfSize = (res * 0.5) - thickness;
    float dist = roundedBoxSDF(pos, halfSize, innerRadius);

    // Dentro da área da tela: não mexe em nada (e não gasta o desfoque)
    if (dist <= 0.0) {
        return base;
    }

    vec3 backdrop = base.rgb;
    if (blurRadius > 0.0) {
        backdrop = blurredScreen(uv, res, blurRadius);
    }

    vec3 glass = mix(backdrop, frameColor, frameAlpha);
    float edge = smoothstep(0.0, 1.5, dist); // suaviza a borda interna
    return vec4(mix(base.rgb, glass, edge), base.a);
}
