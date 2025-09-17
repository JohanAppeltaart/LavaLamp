#version 460

uniform sampler2D gtexture;
uniform int worldTime; 
uniform sampler2D lightmap;

/* DRAWBUFFERS:0 */
layout(location = 0) out vec4 outColor0;

in vec2 texCoord;
in vec3 foliageColor;
in vec2 lightMapCoords;
out float wow;

void main(){
    float wow = (sin(worldTime/10)+1)*10;

    vec3 lightColor = texture(lightmap, lightMapCoords).rgb;
    // outColor0 = texture(gtexture,texCoord/1.02);
    vec4 outputColorData = texture(gtexture,texCoord);
    vec3 outputColor = outputColorData.rgb * foliageColor * lightColor;
    float transparency = outputColorData.a;
    if(transparency < .1){
        discard;
    }
    outColor0 = vec4(outputColor,transparency);
}