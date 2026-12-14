extends RefCounted
## Four little bunches, drawn by the same sector system as the grasses.
static func bouquet(col: Color, variant: int) -> ArrayMesh:
	var g := Geometry.new()
	var leaf := Color("5a7034")
	for j in 5:
		var p := Vector3(cos(2.4*j)*0.14*j,0,sin(2.4*j)*0.11*j)
		var tip := p+Vector3(0.071*cos(j),0.256+0.132*sin(j*4.8),0.071*sin(j))
		g.quad(p,p+Vector3.RIGHT*0.012,tip+Vector3.RIGHT*0.008,tip,leaf)
		for side in [-1,1]:
			var base := p.lerp(tip,0.27)
			var end := base+Vector3(side*0.097,0.097,0.063)
			g.quad(base,base.lerp(end,0.53)+Vector3.BACK*0.036,end,base.lerp(end,0.61)-Vector3.BACK*0.025,leaf.lightened(0.047*j))
		var n := 6 if variant!=1 else 5
		for k in n:
			var a := (k+0.11*j)*TAU/n
			var towards := Vector3(cos(a),0,sin(a))
			var across := Vector3(-towards.z,0,towards.x)
			var petal := tip+towards*(0.059+0.009*cos(j+k))+Vector3.UP*(0.022+0.016*sin(j+k*2))
			var width := 0.03 if variant==1 else 0.016
			g.quad(tip,petal-across*width,petal+towards*0.011,petal+across*width,col.darkened(0.059*(k%3)))
		g.pole(tip+Vector3.UP*0.011,0.016,0.014,0.019,Color("462b22") if variant==1 else Color("eab026"),5)
	return g.mesh()
