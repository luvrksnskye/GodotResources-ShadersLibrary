// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Core/SkyTime/Shaders/sky_light.gdshaderinc
#ifndef SKY_LIGHT_INC
#define SKY_LIGHT_INC
group_uniforms sky_light;
uniform vec4 sky_light_tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
group_uniforms;
#define SKY_NIGHT (sky_light_tint.a)
#define SKY_LIT(c, k) ((c) * mix(vec3(1.0), sky_light_tint.rgb, (k)))
#define SKY_SHADOW(c, k) mix((c), (c) * 0.35 + sky_light_tint.rgb * 0.4, SKY_NIGHT * (k))
#endif
