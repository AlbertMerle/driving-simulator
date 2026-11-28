float luma(vec3 c) {
    return dot(c, vec3(0.299, 0.587, 0.114));
}

vec3 bloom_tap(vec2 uv, float thresh) {
    vec3 s = screen_color(uv).rgb;
    float b = max(luma(s), max(s.r, max(s.g, s.b)) * 0.85);
    float w = smoothstep(thresh, 1.05, b);
    return s * w;
}

vec3 sample_bloom(vec2 uv, vec2 px, float thresh) {
    vec2 c1 = px * 1.25;
    vec2 d1 = px * 1.50;
    vec2 c2 = px * 2.75;

    vec3 b = bloom_tap(uv, thresh) * 0.24;

    b += bloom_tap(uv + vec2( c1.x,  0.0), thresh) * 0.12;
    b += bloom_tap(uv + vec2(-c1.x,  0.0), thresh) * 0.12;
    b += bloom_tap(uv + vec2( 0.0,  c1.y), thresh) * 0.12;
    b += bloom_tap(uv + vec2( 0.0, -c1.y), thresh) * 0.12;

    b += bloom_tap(uv + vec2( d1.x,  d1.y), thresh) * 0.05;
    b += bloom_tap(uv + vec2(-d1.x,  d1.y), thresh) * 0.05;
    b += bloom_tap(uv + vec2( d1.x, -d1.y), thresh) * 0.05;
    b += bloom_tap(uv + vec2(-d1.x, -d1.y), thresh) * 0.05;

    b += bloom_tap(uv + vec2( c2.x,  0.0), thresh) * 0.02;
    b += bloom_tap(uv + vec2(-c2.x,  0.0), thresh) * 0.02;
    b += bloom_tap(uv + vec2( 0.0,  c2.y), thresh) * 0.02;
    b += bloom_tap(uv + vec2( 0.0, -c2.y), thresh) * 0.02;

    return b;
}

void main() {
    vec2 uv = v_uv;
    vec2 px = 1.0 / max(u_resolution, vec2(1.0, 1.0));
    float speed_n = clamp(u_params[0].x, 0.0, 1.0);
    float boost_n = clamp(u_params[0].y, 0.0, 1.0);
    float crash_n = clamp(u_params[0].z, 0.0, 1.0);
    float bloom_amt = clamp(u_params[0].w, 0.0, 1.0);

    vec2 centered = uv - vec2(0.5, 0.5);
    float r2 = dot(centered, centered);

    float fringe = (boost_n * 0.45 + crash_n * 0.9) * smoothstep(0.12, 0.50, r2);
    vec2 shift = centered * px * (fringe * 1.5);

    vec3 col;
    col.r = screen_color(uv + shift).r;
    col.g = screen_color(uv).g;
    col.b = screen_color(uv - shift).b;

    // Soft-knee warm sunset bloom
    vec3 bloom = sample_bloom(uv, px, 0.55) * vec3(1.10, 0.93, 0.76);
    float b_str = bloom_amt * 1.08 + boost_n * 0.12 + crash_n * 0.14;
    col += bloom * (vec3(1.0) - col * 0.55) * b_str;

    // Gentle golden sun-glare wash
    float cam_len = length(u_camera_dir);
    float sun_len = length(u_sun);
    if (cam_len > 0.001 && sun_len > 0.001) {
        float align = max(0.0, dot(u_camera_dir / cam_len, u_sun / sun_len));
        float glare = pow(align, 4.0) * 0.13;
        col += vec3(1.0, 0.80, 0.52) * glare * (1.0 - r2 * 0.50);
    }

    // Soft shadow lift and warm sunset split-tone
    col = col * 0.96 + vec3(0.02);
    float l = luma(col);
    vec3 shadow_tint = vec3(0.95, 0.92, 1.02);
    vec3 hi_tint = vec3(1.09, 0.98, 0.87);
    col *= mix(shadow_tint, hi_tint, smoothstep(0.15, 0.78, l));

    float l_after = luma(col);
    col = mix(vec3(l_after), col, 1.08 + boost_n * 0.06);

    col = col / (vec3(1.0) + max(col - vec3(0.84), vec3(0.0)) * 0.45);
    col = mix(col, vec3(1.0, 0.86, 0.70), crash_n * 0.20);

    float vig = 1.0 - r2 * (0.16 + speed_n * 0.14 + boost_n * 0.10);
    col *= clamp(vig, 0.70, 1.0);

    gl_FragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}
