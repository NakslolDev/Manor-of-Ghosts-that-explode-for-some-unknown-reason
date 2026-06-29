shader_type canvas_item;

const int MAX_ARCS = 16;

//----------------------------------
// AGUJERO CENTRAL
//----------------------------------

uniform float circle_radius = 0.3;
uniform float circle_fade = 0.5;
uniform float circle_strength : hint_range(0.0, 1.0) = 1.0;

//----------------------------------
// ARCOS
//----------------------------------

uniform int arc_count = 1;

uniform float arc_radius[MAX_ARCS];
uniform float arc_fade[MAX_ARCS];

uniform float arc_angle[MAX_ARCS];
uniform float arc_direction[MAX_ARCS];

uniform float arc_strength[MAX_ARCS];

void fragment()
{
    vec4 tex = texture(TEXTURE, UV);

    //----------------------------------
    // POSICIÓN EN PIXELES DEL SPRITE
    //----------------------------------

    vec2 sprite_size =
        vec2(
            1.0 / TEXTURE_PIXEL_SIZE.x,
            1.0 / TEXTURE_PIXEL_SIZE.y
        );

    vec2 center = sprite_size * 0.5;

    vec2 pos = UV * sprite_size;

    vec2 local = pos - center;

    float dist = length(local);

    //----------------------------------
    // ÁNGULO DEL PIXEL
    //----------------------------------

    float pixel_angle = atan(local.y, local.x);

    //----------------------------------
    // INVISIBILIDAD ACUMULADA
    //----------------------------------

    float invisibility = 0.0;

    //----------------------------------
    // CÍRCULO CENTRAL
    //----------------------------------

    float circle_mask =
        1.0 -
        smoothstep(
            circle_radius,
            circle_radius + circle_fade,
            dist
        );

    invisibility = max(
        invisibility,
        circle_mask * circle_strength
    );

    //----------------------------------
    // ARCOS
    //----------------------------------

    for (int i = 0; i < MAX_ARCS; i++)
    {
        if (i >= arc_count)
            break;

        //----------------------------------
        // DIFERENCIA ANGULAR
        //----------------------------------

        float dir = radians(arc_direction[i]);

        float delta =
            abs(
                atan(
                    sin(pixel_angle - dir),
                    cos(pixel_angle - dir)
                )
            );

        //----------------------------------
        // MÁSCARA ANGULAR
        //----------------------------------

        float half_arc =
            radians(
                arc_angle[i] * 0.5
            );

        float angular_mask =
            1.0 -
            smoothstep(
                half_arc,
                half_arc + radians(5.0),
                delta
            );

        //----------------------------------
        // MÁSCARA RADIAL
        //----------------------------------

        float radial_mask =
            1.0 -
            smoothstep(
                arc_radius[i],
                arc_radius[i] + arc_fade[i],
                dist
            );

        //----------------------------------
        // RESULTADO DEL ARCO
        //----------------------------------

        float arc_mask =
            angular_mask *
            radial_mask *
            arc_strength[i];

        invisibility =
            max(
                invisibility,
                arc_mask
            );
    }

    tex.a *= 1.0 - clamp(invisibility, 0.0, 1.0);

    COLOR = tex;
}