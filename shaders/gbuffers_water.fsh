#version 330 compatibility
uniform int worldTime;


uniform sampler2D lightmap;
uniform sampler2D gtexture;

uniform float alphaTestRef = 0.1;

uniform float viewWidth;
uniform float viewHeight;
in vec2 vaUV0; 

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;

	float u_time =  float(worldTime)/10;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;
	

vec3 palette(in float t)
{
    vec3 a = vec3(0.5, 0.5, 0.5); // base
    vec3 b = vec3(0.5, 0.5, 0.5); // amplitude
    vec3 c = vec3(1.0, 1.0, 1.0); // frequency
    vec3 d = vec3(0.0, 0.33, 0.67); // phase
    return a + b * cos(6.283185 * (c * t + d));
}

vec2 randomGradient(vec2 a){
    a = a *0.01;
    float x = dot(a, vec2(123.4, 234.5));
    float y = dot(a, vec2(234.5, 345.6));
    vec2 gradient = vec2(x,y);
    gradient = sin(gradient);
    // gradient = gradient * 54641.5453;
    gradient = gradient * ((u_time+1000.)/10.);

    // gradient =sin(gradient +u_mouse.x/100.);
    gradient = sin(gradient + u_time);
    return gradient;
}

vec2 cubic(vec2 p) {
        return p * p * (3.0 - p * 2.0);
        }

vec2 quintic(vec2 p) {
return p * p * p * (10.0 + p * (-15.0 + p * 6.0));
}

void main(){
	
	
	
    // vec2 uv = gl_FragCoord.xy / u_resolution.xy;
	// vec2 uv = vaUV0/vec2(viewWidth,viewHeight);
	vec2 uv = texcoord;
    vec3 white = vec3(1);
    vec3 black = vec3(0);
    vec3 col = white;

    uv = uv*400;
    vec2 gridId = floor(uv);
    vec2 gridUv = fract(uv);

    vec2 bl = gridId + vec2(0,0);
    vec2 br = gridId + vec2(1,0);
    vec2 tl = gridId + vec2(0,1);
    vec2 tr = gridId + vec2(1,1);

    vec2 Gradbl = randomGradient(bl);
    vec2 Gradbr = randomGradient(br);
    vec2 Gradtl = randomGradient(tl);
    vec2 Gradtr = randomGradient(tr);

    vec2 distFromPixelTobl = gridUv - vec2(0,0);
    vec2 distFromPixelTobr = gridUv - vec2(1,0);
    vec2 distFromPixelTotl = gridUv - vec2(0,1);
    vec2 distFromPixelTotr = gridUv - vec2(1,1);


    float dotBL = dot(Gradbl, distFromPixelTobl);
    float dotBR = dot(Gradbr, distFromPixelTobr);
    float dotTL = dot(Gradtl, distFromPixelTotl);
    float dotTR = dot(Gradtr, distFromPixelTotr);

    // gridUv = smoothstep(0.0, 1.0, gridUv);
    // gridUv = cubic(gridUv);
    gridUv = quintic(gridUv);

    float b  = mix(dotBL, dotBR, gridUv.x);
    float t  = mix(dotTL, dotTR, gridUv.x);


    float perlin = mix(b,t, gridUv.y);

    col = vec3(perlin + 0.1);

    float billow = (abs( .1-perlin)-.1 )*100.;

    // col = palette(billow/10.);
    col = vec3(billow);

    if( col.r < 1.){
        col = vec3(1.0, 0.0, 1.0);
        col = palette(perlin+u_time/10.);
    }else{
        col = vec3(0);
    }


    // col*= palette(permute(vec4(uv.x)).x);
    // gl_FragColor = vec4(col, 1.0);

	// color = texture(gtexture, texcoord) * vec4(col, 1);
	color = vec4(col,1);
	color *= texture(lightmap, lmcoord);
	if (color.a < alphaTestRef) {
		discard;
	}
}