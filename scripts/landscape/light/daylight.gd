extends RefCounted
## A single day of light described at a few significant moments. The RGB
## columns describe the exposure of sunlit surfaces and light scattered from
## the sky, respectively. Colors are sRGB coefficients used on palette art.
## minute, exposure, sky, loss of chroma, sun strength and shadow endpoint per
## vertical pixel. The dark interval wraps at midnight.
const HOURS := [
	[0,    Vector3(.41,.47,.75), Vector3(.012,.027,.095), .17, .10, Vector2(-.23,.20)],
	[285,  Vector3(.43,.54,.83), Vector3(.023,.031,.123), .34, .11, Vector2(.84,.37)],
	[345,  Vector3(.76,.64,.84), Vector3(.104,.062,.116), .20, .33, Vector2(.86,.40)],
	[383,  Vector3(1.13,.93,.82),Vector3(.079,.032,.064), .06, .73, Vector2(.72,.38)],
	[487,  Vector3(1.09,1.05,.93),Vector3(.026,.012,.016),-.05,.95,Vector2(.53,.33)],
	[662,  Vector3(1.10,1.08,.98),Vector3(.009,.003,.006),-.05,1., Vector2(.28,.22)],
	[775,  Vector3(1.06,1.07,1.05),Vector3(.005,.003,.003),-.04,1.,Vector2(-.02,.18)],
	[932,  Vector3(1.15,1.04,.92),Vector3(.014,.007,.012),-.04,.95,Vector2(-.37,.26)],
	[1048, Vector3(1.13,.96,.78), Vector3(.058,.024,.035), .00, .83, Vector2(-.64,.33)],
	[1105, Vector3(1.10,.84,.76), Vector3(.077,.043,.073), .06, .51, Vector2(-.91,.41)],
	[1160, Vector3(.56,.53,.86), Vector3(.066,.036,.127), .28, .12, Vector2(-.51,.28)],
	[1240, Vector3(.43,.50,.78), Vector3(.015,.032,.115), .18, .10, Vector2(-.23,.20)],
	[1440, Vector3(.41,.47,.75), Vector3(.012,.027,.095), .17, .10, Vector2(-.23,.20)],
]
const CONDITIONS := {
	"clear":[Vector3.ONE, Vector3.ZERO, 1.0, 0.0, 0.0],
	"wind":[Vector3(.98,1.00,1.03), Vector3(.007,.008,.012), .80,.03, .06],
	"rain":[Vector3(.72,.82,.99),Vector3(.057,.065,.083), .14,.26,.28],
	"snow":[Vector3(.87,.95,1.04),Vector3(.08,.08,.12), .43,.20,.11],
}

static func evaluate(minutes:float,condition:String)->Dictionary:
	var m:=fposmod(minutes,1440)
	var i:=1
	while m>float(HOURS[i][0]):i+=1
	var a:Array=HOURS[i-1]
	var b:Array=HOURS[i]
	var t:=smoothstep(float(a[0]),float(b[0]),m)
	var exposure:=Vector3(a[1]).lerp(Vector3(b[1]),t)
	var sky:=Vector3(a[2]).lerp(Vector3(b[2]),t)
	var sat:=lerpf(a[3],b[3],t)
	var solar:=lerpf(a[4],b[4],t)
	var shade:=Vector2(a[5]).lerp(Vector2(b[5]),t)
	var weather:Array=CONDITIONS.get(condition,CONDITIONS.clear)
	var cloud:=float(weather[4])
	var effect:=.21+.79*solar
	var night:=1.0-smoothstep(325,418,m)+smoothstep(1047,1179,m)
	return {
		"wind":2.0 if condition=="wind" else 1.0 if condition=="rain" else 0.0,
		"exposure":exposure*Vector3.ONE.lerp(weather[0],effect),
		"scatter":sky+Vector3(weather[1])*effect,"desaturate":sat+effect*weather[3],
		"sun":solar*weather[2],"direction":shade,
		"night":night+cloud*(1-night)*(.3+.7*(1-solar)),
		"rays":smoothstep(355,451,m)*(1.0-smoothstep(491,700,m))*weather[2],
	}

