shader_type canvas_item;

uniform vec2 deformation = vec2(0,0);
uniform float sideWaysDeformationFactor = 0;
uniform float knockbackFactor = 0;

void vertex() {
	// Called for every vertex the material is visible on.
	vec2 deformationStrength = abs(deformation);
	float sideWaysDeformation = min(deformationStrength.x, deformationStrength.y);
	float spriteWidth = abs(VERTEX.x);
	if (sign (VERTEX.y) != sign(deformation.y)) {
		VERTEX.x += sideWaysDeformation * sideWaysDeformationFactor * spriteWidth * sign(deformation.x);
	}

vec2 scale = 1.0 - deformationStrength;

vec2 vertexOld = VERTEX;
VERTEX.x = vertexOld.x * scale.x / scale.y;
VERTEX.y = vertexOld.y * scale.y / scale.x;
VERTEX.xy += deformation * spriteWidth * knockbackFactor;
}
void fragment() {
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
