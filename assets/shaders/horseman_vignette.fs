#if defined(VERTEX) || __VERSION__ > 100 || defined(GL_FRAGMENT_PRECISION_HIGH)
    #define MY_HIGHP_OR_MEDIUMP highp
#else
    #define MY_HIGHP_OR_MEDIUMP mediump
#endif

extern MY_HIGHP_OR_MEDIUMP number intensity;
extern MY_HIGHP_OR_MEDIUMP vec3 tint;

vec4 effect(vec4 colour, Image texture, vec2 texture_coords, vec2 screen_coords)
{
    vec4 base = Texel(texture, texture_coords);
    vec2 centred = (texture_coords - vec2(0.5)) * 2.0;
    float edge = max(abs(centred.x), abs(centred.y));
    float radial = length(centred * vec2(0.8, 1.0)) * 0.72;
    float v = smoothstep(0.45, 1.05, mix(edge, radial, 0.5));
    v = v * v;
    float amount = clamp(v * intensity * 0.65, 0.0, 0.9);
    return vec4(mix(base.rgb, tint, amount), base.a);
}
