// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Core/SkyTime/Shaders/sky_light.gdshaderinc
#ifndef LANDSCAPE_SKY_LIGHT_INC
#define LANDSCAPE_SKY_LIGHT_INC
global uniform vec4 sky_light_tint;

#define SKY_NIGHT (sky_light_tint.a)
#define sky_lit(col, k) ((col) * mix(vec3(1.0), sky_light_tint.rgb, (k)))
#define sky_shadow(day_shadow, k) mix((day_shadow), (day_shadow) * 0.35 + sky_light_tint.rgb * 0.4, SKY_NIGHT * (k))
#define sky_terminator(day_tint, k) mix((day_tint), vec3(0.62, 0.86, 1.12), SKY_NIGHT * (k))
#endif
