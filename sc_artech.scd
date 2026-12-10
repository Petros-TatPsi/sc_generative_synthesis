(
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////server////////////////
s.options.memSize=8192*16;
s.options.numWireBufs = 64*16;
s.options.maxNodes = 1024*16;
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////interface////////////////
s.options.numOutputBusChannels=5;
//s.options.numInputBusChannels=2;
s.options.sampleRate = 44100;
//s.options.device= ("ASIO : ASIO4ALL t2");
//ServerOptions.inDevices
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////recording settings////////////////
//s.recChannels=2;
//s.recHeaderFormat="aiff"
//s.recSampleFormat="intemper6"
)

s.boot
s.scope;
s.meter;
s.freqscope;
s.makeGui(w);

//////////////////////////////////////////////////////////////////////////////////////////////////////////δραμο///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
(
Buffer.freeAll;
(~n=1.neg;
~array=28.collect{var set;~n=~n+1; set=2.pow(~n/56);
	//((~n+1)/~n)
	((cos(pi/set) * cos(0.5pi/set))*(sin(pi/set) * cos(0.5pi/set))*(sin((0.5pi/set))))
};
~bufferSize = 2048*8;
~signalSize = 1024*8);
(~nr=1.neg;
~arrayr=496.collect{var set;~nr=~nr+1; set=2.pow(~nr/992);
	//((~n+1)/~n)
	((cos(pi/set) * cos(0.5pi/set))*(sin(pi/set) * cos(0.5pi/set))*(sin((0.5pi/set))))
};
~bufferSizer = 2048*8;
~signalSizer = 1024*8);

( ~wp= Buffer.alloc(s,~bufferSize);
{var signal, wt, ph=[0pi];
signal=Signal.sineFill(~signalSize,~array,ph);
wt = signal.asWavetable;
~wp.loadCollection(wt);
//signal.plot;
}.value;
);
( ~w= Buffer.alloc(s,~bufferSizer);
{var signal, wt, ph=[0pi];
signal=Signal.sineFill(~signalSizer,~arrayr,ph);
wt = signal.asWavetable;
~w.loadCollection(wt);
//signal.plot;
}.value;
);
)

(
SynthDef(\tech, {
arg pann=1, mix=0.1, m=2, limith=1, limitb=1, tempo=1, hat=8, attack=100, gain=1, dec=1, n=1;
var freqh, freqb, php=0, sigh=0, sigh1=0, sigb=0, sigb1=0, envh, envb, temper;
var hx, hy, hz, tx, ty ,tz, az ,el, mx, my, control,group, angle=0pi;

angle=LFSaw.kr(pann,mul:pi);
control = exp(Complex(0,1)*angle);

mx = control.real;
my = control.imag;
az = (mx*pi);
el = (my*0.5pi);

hx=(Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho);
hy=(Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho);
hz=(Complex(sin(el*n),sin(el*n)).rho);
group=(hx+hy+hz);

x = ((cos(az) * cos(el)));
y = ((sin(az) * cos(el)));
z = ((sin(el)));
temper=(x*y*z);

tx = 2.pow((x * 992.neg).round(1) / 992);
ty = 2.pow((y * 992.neg).round(1) / 992);
tz = 2.pow((z * 992.neg).round(1) / 992);
freqb = tempo*(1 + 1.sqrt);
freqh = hat*(1 + 1.sqrt)*tempo;

sigb =  (Osc.ar(~wp.bufnum,freqb, phase:php, mul:1).fold2(limitb));
sigb1 =  (Osc.ar(~wp.bufnum,freqb, phase:php +0.00001pi.rand2, mul:1).fold2(limitb));
sigh =  (Osc.ar(~w.bufnum,freqh , phase:php, mul:1).fold2(limith));
sigh1 =  (Osc.ar(~w.bufnum,freqh, phase:php+0.0001pi.rand2, mul:1).fold2(limith));

envh=EnvGen.ar(Env.perc((freqh.reciprocal / attack), freqh.reciprocal), gate: Trig.kr(Impulse.kr(freqh*tempo)), levelScale:gain);
envb=EnvGen.ar(Env.perc((freqb.reciprocal / attack), freqb.reciprocal / dec), gate: Trig.kr(Impulse.kr(freqb*tempo)), levelScale:gain);

Out.ar(0, LeakDC.ar(FreeVerb.ar(sigb.fold2(2.sqrt), (mix/2), tz, mul:limitb.sqrt.reciprocal*1), mul:envb));
Out.ar(0, LeakDC.ar(FreeVerb.ar(sigb1.fold2(2.sqrt), (mix/2), tz, mul:limitb.sqrt.reciprocal*1), mul:envb*1));
Out.ar(1, Pan2.ar(LeakDC.ar(FreeVerb.ar(sigh.fold2(2.sqrt), (mix/1), tx, mul:limith.sqrt.reciprocal*1), mul:envh*1),x));
Out.ar(1, Pan2.ar(LeakDC.ar(FreeVerb.ar( sigh1.fold2(2.sqrt), (mix/1), ty, mul:limith.sqrt.reciprocal*1), mul:envh*1),y));
}).add;
);
(
~run=Synth.new(\tech).register;


~run.set(\m,1, \n,1, \pann,0.1, \hat,8, \attack,100,

	\limitb,0.5,

	\gain,1,\tempo,1 , \dec,10, \out,0.rand, \mix,1, \limith,1,);


(
~runs=Synth.new(\wave).register;


(
~runs.set(
	\shape,0.1, \resonance,0.1, \drive,0.01, \overdrive,0.01,

	\limit,2, \mix,0.7, \key, 0, \fm_range,0,

	\mod,256, \pann_field, 2, \pann_lfo,128.reciprocal, \m,0, \n,3,

     \decay,4, \tempo,32,

	 \fund,2,

	\gain,1,

	\attack,0.01,

	\line,0.05,

	\outx, [0,1,2,3],
	\outy, [2,3,4,5],
	\outz, [4,5,6,7]));
)
)

///////////////////////mod routines
(
~hat_pann = Routine({loop{
//~run.set(\out, 1.rand);
(4.reciprocal).wait;
}});
);

~hat_pann.play;
~hat_pann.stop

(
~pann = Routine({loop{
~runs.set(\outx, [0,1,2,3].rotate(24.rand));
(4.reciprocal).wait;
~runs.set(\outy, [2,3,4,5].rotate(24.rand));
(4.reciprocal).wait;
~runs.set(\outz, [4,5,6,7].rotate(24.rand));
(2.reciprocal).wait;
}});
);

~pann.play;
~pann.stop;
~pann.pause;

//////////////////////////////////////////////////////////////midi
(MIDIClient.init;  MIDIIn.connect;
//MIDIFunc.trace(true);

(MIDIdef.cc(\knob0, {|val, num, chan|
var tempo;
tempo = val.linlin(0, 127, 512.reciprocal, 16).round(512.reciprocal);
tempo.postln;
~run.set(\pann, tempo);
~runs.set(\mod,tempo);
}, 0));

(MIDIdef.cc(\knob1, {|val, num, chan|
var tempo;
tempo = val.linlin(0, 127, 1/4, 64).round(1/4);
tempo.postln;
~runs.set(\tempo,tempo);
}, 1));

(MIDIdef.cc(\knob2, {|val, num, chan|
var tempo;
tempo = val.linlin(0, 127, 1/4, 2).round(1/4);
tempo.postln;
~run.set(\tempo,tempo);
}, 2));

(MIDIdef.cc(\knob3, {|val, num, chan|
var gain;
gain = val.linlin(0, 127, 0,4).round(1).asInteger;
gain.postln;
~run.set(\m,gain);
~runs.set( \m,gain);
~run.set(\n,gain+1);
~runs.set( \n,gain+1)
}, 3));

(MIDIdef.cc(\knob4, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 0.1, 8);
limit.postln;
~runs.set(\decay,limit)
}, 4));

(MIDIdef.cc(\knob5, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 128.reciprocal, 1);
limit.postln;
~runs.set(\pann_lfo,limit);
}, 5));

(MIDIdef.cc(\knob6, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 1, 16).round(1).asInteger;
limit.postln;
~run.set(\hat,limit);
}, 6));

(MIDIdef.cc(\knob7, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 1, 1000);
limit.postln;
~run.set(\attack,limit);
}, 7));

(MIDIdef.cc(\knob8, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 0.5,100);
limit.postln;
~run.set(\dec,limit);
}, 8));

(MIDIdef.cc(\knob9, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 0.001, 1);
limit.postln;
~run.set(\mix,limit,);
~runs.set(\mix,limit)
}, 9));

(MIDIdef.cc(\knob10, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 0.01, 3.sqrt);
limit.postln;
~run.set( \limith,limit);
}, 10));

(MIDIdef.cc(\knob11, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 0.1, 3.sqrt);
limit.postln;
~runs.set(\limit,limit)
}, 11));

(MIDIdef.cc(\knob12, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 0.01, 3.sqrt);
limit.postln;
~run.set(\gain,limit);
}, 12));

(MIDIdef.cc(\knob13, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 1, 4);
limit.postln;
~runs.set(\pann_field,limit)
}, 13));

(MIDIdef.cc(\knob14, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 0, 992).round(1).asInteger;
limit.postln;
~runs.set(\fm_range,limit)
}, 14));

(MIDIdef.cc(\knob15, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 0.01, 1);
limit.postln;
~runs.set(\shape,limit)
}, 15));

(MIDIdef.cc(\knob16, {|val, num, chan|
var limit;
limit = val.linlin(0, 127, 0.001, 1);
limit.postln;
~runs.set(\overdrive,limit)
}, 16));


(MIDIdef.cc(\pad0, {|val, num, chan, sec|
var ton;
if(val > 0, ton=0);
ton.postln;
}, 17));
(MIDIdef.cc(\pad1, {|val, num, chan, sec|
var ton;
if(val > 0, ton=2);
ton.postln;
}, 18));
(MIDIdef.cc(\pad2, {|val, num, chan, sec|
var ton;
if(val > 0, ton=3);
ton.postln;
}, 19));
(MIDIdef.cc(\pad3, {|val, num, chan, sec|
var ton;
if(val > 0, ton=5);
ton.postln;
}, 20));
(MIDIdef.cc(\pad4, {|val, num, chan, sec|
var ton;
if(val > 0, ton=7);
ton.postln;
}, 21));
(MIDIdef.cc(\pad5, {|val, num, chan, sec|
var ton;
if(val > 0, ton=9);
ton.postln;
}, 22));
(MIDIdef.cc(\pad6, {|val, num, chan, sec|
var ton;
if(val > 0, ton=10);
ton.postln;
}, 23));
(MIDIdef.cc(\pad7, {|val, num, chan, sec|
var ton;
if(val > 0, ton=1);
ton.postln;
}, 24));
(MIDIdef.cc(\pad8, {|val, num, chan, sec|
var ton;
if(val > 0, ton=8);
ton.postln;
}, 25));
(MIDIdef.cc(\pad9, {|val, num, chan, sec|
var ton;
if(val > 0, ton=4);
ton.postln;
}, 26));
(MIDIdef.cc(\pad10, {|val, num, chan, sec|
var ton;
if(val > 0, ton=11);
ton.postln;
}, 27));
(MIDIdef.cc(\pad11, {|val, num, chan, sec|
var ton;
if(val > 0, ton=5);
ton.postln;
}, 28));
)



////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////δρονο
///////////////capacitance mode array for animatory control note
/*(~gold = (2pi - (2pi / ((1 + 5.sqrt) / 2))); ~silver = (2pi - (2pi / ((1 + 2.sqrt)))));
~count=16; thisThread.randSeed = 1923; ~nth=0; ~nph=0;
~a=~count.collect{~nth=(~nth+(pi/~count)).wrap(0,0.5pi)}; ~b=~count.collect{~nph=(~nph+(0.5pi/~count)).wrap(0,0.5pi)};
~theta=~count.collect{|i| ~a.[i]}; ~phi=~count.collect{|i| ~b.[i]};*/
/////////////spherical harmonic torus collapse on z at harmonics 1,3,5,7....
(
(~nv=0;~arrayv=56.collect{~nv=~nv+1;2.pow(~nv/56);
	((~nv+1)/~nv)
	//var set;~n=~n+1; set=2.pow(~n/56);
	//((cos(pi/set) * cos(0.5pi/set))*(sin(pi/set) * cos(0.5pi/set))*(sin((0.5pi/set))))
};
~bufferSizev = 2048*8;
~signalSizev = 1024*8);
( ~wv= Buffer.alloc(s,~bufferSizev);
{var signal, wt, ph=[0pi];
signal=Signal.sineFill(~signalSizev,~arrayv,ph);  wt = signal.asWavetable;  ~wv.loadCollection(wt);
	signal.plot;
}.value;
)
)



(
SynthDef(\wave, {
arg m=1, n=1, mix=0.1, gain=5, fund=2, mod=0.1, pann_lfo=1, drive=0.01, limit=1, tempo=1, key=0,
	   pann_field=2, shape=0.1, resonance=0.1, attack=0.01, decay=2, overdrive=5, line=0.1, fm_range=0;

var gl=(2pi - (2pi / ((1 + 5.sqrt) / 2)));
var si=(2pi - (2pi / ((1 + 2.sqrt))));
var ret=0, iter=3, speakers=8, set, pos1, pos2, pos3, current;
var x, y, z, angle, mx, my, control, amp, pann, az=0 ,el=0, az0=0;
var tx, ty, tz, hx, hy, hz, rx, ry, rz, sig1, sig2, sig3, temper, env, freq, tone,mag=2;
////8ch ring on x,y,z of octahedron, that is xy plane, xz plane and yz plane
////outx is xy plane, outy is xz plane, outz is yz plane
//var outx = NamedControl.kr(\outx, [0,1,2,3,4,5,6,7]);
//var outy = NamedControl.kr(\outy, [0,8,9,10,4,11,12,13]);
//var outz = NamedControl.kr(\outz, [2,14,9,15,6,16,12,17]);
//[0,1,2,3,4,5,6,7]
//[2,3,4,5,6,7,8,9]
//[4,5,6,7,8,9,10,11]
///for eficiency geodesic rings are compresed to 8 channels of three instances
///for which routine rotates to plane phases
///quad tetrahedron for further compression under same named control princible
//var outx = NamedControl.kr(\outx, [0,1,2,3]);
//var outy = NamedControl.kr(\outy, [1,3,0,2]);
//var outz = NamedControl.kr(\outz, [1,3,0,2]);
var outx = NamedControl.kr(\outx, [0,1,2,3]);
var outy = NamedControl.kr(\outy, [2,3,4,5]);
var outz = NamedControl.kr(\outz, [4,5,6,7]);
var wrappedOut = { |busArray, signalArray|  [busArray, signalArray].flop.do { |pair| Out.ar(pair[0], pair[1])}};

env=EnvGen.ar(Env.perc(attack, decay), Trig.kr(Impulse.kr(tempo*(1+0).reciprocal)), gain, doneAction:0);
//env=1;

pann=LFSaw.kr(mod, mul: 0.5pi);
//control=exp(Complex(0,1)*pann);
//el = (control.imag*0.5pi);
el = pann;
current=(Saw.ar(fund).fold2(drive)+overdrive);
tone=2.pow(key/12);

speakers.do{
ret=az0;
iter.do{
//az = (az+(pi/iter)).wrap(az0, (az0+(pi/speakers)));
az = (az+si).wrap(az0, (az0+(pi/speakers)));
el = (el+gl).wrap2(0.5pi);

hx=(Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho);
hy=(Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho);
hz=(Complex(sin(el*n),sin(el*n)).rho);
set=(hx+hy+hz);

x = ((cos(az) * cos(el))*mag);  y = ((sin(az) * cos(el))*mag);  z = ((sin(el))*mag);

tx = 2.pow((x * (992-fm_range)).round(1) / 992);
ty = 2.pow((y * (992-fm_range)).round(1) / 992);
tz = 2.pow((z * (992-fm_range)).round(1) / 992);
rx = 2.pow((x * (992.neg+fm_range)).round(1) / 992);
ry = 2.pow((y * (992.neg+fm_range)).round(1) / 992);
rz = 2.pow((z * (992.neg+fm_range)).round(1) / 992);


temper=(tx*ty*tz);
amp=(tone.reciprocal*temper.reciprocal * iter.reciprocal* speakers.reciprocal);
ret=(ret+(pi/iter)).wrap(pi.neg,pi);
freq=(fund*55*tone*temper);

sig1=((SinOsc.ar((freq*temper) , phase:((ret+(x*pi)).wrap(pi.neg,pi)), mul:(amp*x.sign)))*
		(Osc.ar(~wv.bufnum, (freq*temper) , phase:((ret+(x*pi)).wrap(pi.neg,pi)), mul:(amp*x.sign*temper.reciprocal)).fold2(shape)+(line*2)));

sig2=((SinOsc.ar((freq*temper) , phase:((ret+(y*pi)+0.5pi).wrap(pi.neg,pi)), mul:(amp*y.sign)))*
	(Osc.ar(~wv.bufnum, (freq*temper), phase:((ret+(y*pi)+0.5pi).wrap(pi.neg,pi)), mul:(amp*y.sign*temper.reciprocal)).fold2(shape)+(line*2)));

sig3=((SinOsc.ar((freq*temper) , phase:((ret+(z*pi)+0.5pi).wrap(pi.neg,pi)), mul:(amp*z.sign)))*
	(Osc.ar(~wv.bufnum, (freq*temper), phase:((ret+(z*pi)+0.5pi).wrap(pi.neg,pi)), mul:(amp*z.sign*temper.reciprocal)).fold2(shape)+(line*2)));

////for no carrier sig, feedbackform waveform
//sig1=BPF.ar(sig1, (freq*temper), resonance, (resonance.sqrt.reciprocal * shape.sqrt.reciprocal));
//sig2=BPF.ar(sig2, (freq*temper), resonance, (resonance.sqrt.reciprocal * shape.sqrt.reciprocal));
//sig3=BPF.ar(sig3, (freq*temper), resonance, (resonance.sqrt.reciprocal * shape.sqrt.reciprocal));

pos1=LFSaw.kr((pann_lfo*tx), iphase:1);
pos2=LFSaw.kr((pann_lfo*ty), iphase:0.5);
pos3=LFSaw.kr((pann_lfo*tz), iphase:0.5);

};

wrappedOut.value(outx, PanAz.ar(4,LeakDC.ar(
FreeVerb.ar((current*sig1).fold2(limit), (mix*1), rx), mul:set), pos:(pos1+x).wrap2(1), width:(pann_field), level:(line+env)));
wrappedOut.value(outy, PanAz.ar(4,LeakDC.ar(
FreeVerb.ar((current*sig2).fold2(limit), (mix*1), ry), mul:set), pos:(pos2+y).wrap2(1), width:(pann_field), level:(line+env)));
wrappedOut.value(outz, PanAz.ar(4,LeakDC.ar(
FreeVerb.ar((current*sig3).fold2(limit), (mix*1), rz), mul:set), pos:(pos3+z).wrap2(1), width:(pann_field), level:(line+env)));
//az=(az+(pi/speakers)).wrap(pi.neg,pi);
//az0=(az0+gl).wrap(pi.neg,pi);
az=(az+gl).wrap(pi.neg,pi);
az0=(az0+gl).wrap(pi.neg,pi);
}
}).add;
);


























/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////notes

/*~ttheta=[1.57079633, -1.57079633,  1.57079633, -1.57079633,
  0.55357436,  2.58801829, -0.55357436, -2.58801829,
  0.00000000,  3.14159265,  0.00000000,  3.14159265];
~tphi=[1.01722197,  1.01722197, -1.01722197, -1.01722197,
  0.00000000,  0.00000000,  0.00000000,  0.00000000,
  0.55357436,  0.55357436, -0.55357436, -0.55357436];*/
///animatory modulation on tona array/// and abstract generative animation
/*//////////////////////////////////////////////randomset
(
~count=1024;
thisThread.randSeed = 1923;
~a=~count.collect{pi.rand2};
~b=~count.collect{0.5pi.rand2};
~theta=~count.collect{|i| ~a.[i]};
~phi=~count.collect{|i| ~b.[i]};
)*/
/*////////////////////icosahedron
(
~ttheta=[1.57079633, -1.57079633,  1.57079633, -1.57079633,
  0.55357436,  2.58801829, -0.55357436, -2.58801829,
  0.00000000,  3.14159265,  0.00000000,  3.14159265];
~tphi=[1.01722197,  1.01722197, -1.01722197, -1.01722197,
  0.00000000,  0.00000000,  0.00000000,  0.00000000,
  0.55357436,  0.55357436, -0.55357436, -0.55357436];
12.do{~tphi=~tphi++~tphi};
12.do{~ttheta=~ttheta++~ttheta};
)*/
/*
(~dvtn = 0.0001pi.rand2;
//~dvtn =0;
~ttheta=[45.degrad+~dvtn.rand2, 45.neg.degrad+~dvtn.rand2,
			135.degrad+~dvtn.rand2, 135.neg.degrad+~dvtn.rand2];
~tphi=[35.26439.degrad+~dvtn.rand2, 35.26439.neg.degrad+~dvtn.rand2,
		35.26439.neg.degrad+~dvtn.rand2, 35.26439.degrad+~dvtn.rand2];

8.do{~tphi=~tphi++~tphi};
8.do{~ttheta=~ttheta++~ttheta};
);
//~count=~ttheta.size;
///////scale seq
({
var n = 2048;
~idx = Array.fill(n, { |i|
((i / (n - 1)).linexp(0, 1, 1000, 1) - 1).round.asInteger
});
~idx1 = Array.fill(n, { |i|
((i / (n - 1)).linexp(0, 1, 2000, 1) - 1).round.asInteger
});
//~idx.postln;
}.defer;
);
1.wait;
~idx=~idx++~idx.reverse;
~idx1=~idx1++~idx1.reverse;
~s1=Pseq(~idx,inf).asStream;
~s2=Pseq(~idx1,inf).asStream;

//~scset = 256.collect{var n=1.neg; n=n+1};
//////////////////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////plotter//////////////////////////////////////////////////fusion cosmography animation
0.01.wait;
({
var data = [], window, view, plot0, graph, run=true, ssize=1000, indx=0, polytope=128, axis = 0,k=0;
var g=(2pi - (2pi / ((1 + 5.sqrt) / 2))), s=(2pi - (2pi / ((1 + 2.sqrt)))), cv_temp=992, radia=1, cx,cy,cz;
var theta, phi, az, el, x, y, z, space=0.5pi, mx, my, cth, cel, sth, sel, control, angle=0.5pi, t1,t2,t3,set,rset;
var sx1, sy1, sz1, s1=750, naz1, nel1, sx2, sy2, sz2, s2=1, naz2, nel2, coordinates=[],s0=(ssize/12),set1 ,set2;
var m1=k, n1=(k+1), m2=(k+2), n2=(k+3), m3=(k+3), n3=(k+4), sound_data;

////////////////////////
Routine({loop{
k=0;
m1=k;
n1=(k+0);
m2=(k+1);
n2=(k+1);
m3=(k+2);
n3=(k+2);
//////polytope
indx=0;
data=[];
coordinates=[];
~note_data=[];
polytope.do{
////////////////////////data return
//theta = ~theta.[indx];
//phi = ~phi.[indx];
theta = ~ttheta.[indx.wrap(0,127)];
phi = ~tphi.[indx.wrap(0,127)];
//////////////////////////////
az = theta;
el = phi;
//////////////////////////////////////////////////
//cth = ((m * cos(az)) + cos(m * az));
//cel = ((n * cos(el)) + cos(n * el));
//sth = ((m * sin(az)) + sin(m * az));
//sel = ((n * sin(el)) + sin(n * el));
////////////////////////
set = (((Complex(cos(az*m1),cos(az*m1)).rho * Complex(cos(el*n1),cos(el*n1)).rho)) +
		((Complex(sin(az*m1),cos(az*m1)).rho * Complex(cos(el*n1),cos(el*n1)).rho)) +
		(Complex(sin(el*n1),sin(el*n1)).rho))/2.sqrt;
////////////////////////
x = ((cos(az)*cos(el)) * set) * s0;
y = ((sin(az)*cos(el)) * set) * s0;
z = (sin(el)*set) * s0;
//x = ((cth *  cel) * set) * s0;
//y = ((sth *  cel) * set) * s0;
//z = (sel * set ) * s0;
//////////////////////////////////////////sat
naz1= (az + pi.rand2);
nel1= (el + 0.5pi.rand2);
set1 = (((Complex(cos(naz1*m2),cos(naz1*m2)).rho * Complex(cos(nel1*n2),cos(nel1*n2)).rho)) +
((Complex(sin(naz1*m2),cos(naz1*m2)).rho * Complex(cos(nel1*n2),cos(nel1*n2)).rho)) +
(Complex(sin(nel1*n2),sin(nel1*n2)).rho))/2.sqrt;
////////////////////////
sx1 = x + (cos(naz1)*cos(nel1)*s1*set1);
sy1 = y + (sin(naz1)*cos(nel1)*s1*set1);
sz1 = z + (sin(nel1)*s1*set1);
////////////////////////
naz2= (naz1 + pi.rand2);
nel2= (nel1 + 0.5pi.rand2);
set2 = (((Complex(cos(naz2*m3),cos(naz2*m3)).rho * Complex(cos(nel2*n3),cos(nel2*n3)).rho)) +
((Complex(sin(naz2*m3),cos(naz2*m3)).rho * Complex(cos(nel2*n3),cos(nel2*n3)).rho)) +
(Complex(sin(nel2*n3),sin(nel2*n3)).rho))/2.sqrt;
////////////////////////
////////////////////////
sx2 = sx1 + (cos(naz2)*cos(nel2)*s2*set2);
sy2 = sy1 + (sin(naz2)*cos(nel2)*s2*set2);
sz2 = sz1 + (sin(nel2)*s2*set2);
////////////////////////
indx = indx + 1;
/////////////////////////////////////////////////data clock set
data=data++[[sx2,sy2,sz2]];
~note_data=~note_data++[[sx2,sy2,sz2]];
};
s1 = ~s1.next;
s2 =	~s2.next;
//s1=(s1-1).wrap(100,750);
//s2=(s2-1).wrap(1,20);
s1=(s1+0.999.rand2);
s2=(s2+1.999.rand2);
coordinates=coordinates++data;
~scset=(~note_data.[polytope.rand] / 250).abs.round(1).asInteger;
~nx = (~note_data.[0] /1000);
~ny = (~note_data.[1] /1000);
~nz = (~note_data.[2] /1000);
//view.refresh;
(1/4).wait;
}}).play(AppClock);

////////////////////////window and plotter..
window = Window.new("plotnest1", Rect(40, 40, ssize, ssize)).front;
view = UserView.new(window, Rect(0, 0, ssize, ssize)).background_(Color.black);
plot0 = ScatterView3d(view, Rect(0, 0, ssize, ssize), coordinates, [ssize.neg, ssize].asSpec);
////////////////////////
plot0.drawMethod = \fillRect;
plot0.symbolColor = Color.white;
plot0.symbolSize = 2;
plot0.background = Color.black;
////////////////////////
Routine({loop{
{
plot0.data=coordinates.clip2(ssize/2.sqrt);
axis = axis + (pi/128);
plot0.rot(axis, axis, axis);
view.refresh;
}.defer;
(1/4).wait;
 }
}).play(AppClock);
////////////////////////
}.defer);*/



/////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////plotter/
(
~count=1024;
thisThread.randSeed = 1923;
~a=~count.collect{pi.rand2};
~b=~count.collect{0.5pi.rand2};
~theta=~count.collect{|i| ~a.[i]};
~phi=~count.collect{|i| ~b.[i]};
)


({
var telemouse;
var data = [], window, view, plot0, graph, run=true, ssize=1000, indx=0, polytope=512, axis = 0,k=1;
var g=(2pi - (2pi / ((1 + 5.sqrt) / 2))), s=(2pi - (2pi / ((1 + 2.sqrt)))), cv_temp=992, radia=1, cx,cy,cz;
var theta, phi, az, el, x, y, z, m=0, n=1, space=0.5pi, mx, my, cth, cel, sth, sel, control, angle=0.5pi, t1,t2,t3,set,rset;
var sx1, sy1, sz1, s1=1000, naz1, nel1, sx2, sy2, sz2, s2=10, naz2, nel2, coordinates=[],s0=200;

////////////////////////
Routine({loop{
//s1=29.rand;
//s2=199.rand;
//////polytope
indx=0;
data=[];
coordinates=[];
polytope.do{
////////////////////////data return
//theta = ~theta.[indx];
//phi = ~phi.[indx];
theta = ~theta.[indx];
phi = ~phi.[indx];
//////////////////////////////
az = theta;
el = phi;
//////////////////////////////////////////////////
cth = ((m * cos(az)) + cos(m * az));
cel = ((n * cos(el)) + cos(n * el));
sth = ((m * sin(az)) + sin(m * az));
sel = ((n * sin(el)) + sin(n * el));
////////////////////////
set = (((Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
		((Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
		(Complex(sin(el*n),sin(el*n)).rho));
////////////////////////
x = ((cos(az)*cos(el)) * set) * s0;
y = ((sin(az)*cos(el)) * set) * s0;
z = (sin(el)*set) * s0;
//x = ((cth *  cel) * set) * s0;
//y = ((sth *  cel) * set) * s0;
//z = (sel * set ) * s0;
//////////////////////////////////////////sat
naz1= (az + az.rand2);
nel1= (el + el.rand2);
////////////////////////
sx1 = x + (cos(naz1)*cos(nel1)*s1);
sy1 = y + (sin(naz1)*cos(nel1)*s1);
sz1 = z + (sin(nel1)*s1);
////////////////////////
naz2= (naz1 + pi.rand2);
nel2= (nel1 + 0.5pi.rand2);
////////////////////////
sx2 = sx1 + (cos(naz2)*cos(nel2)*s2);
sy2 = sy1 + (sin(naz2)*cos(nel2)*s2);
sz2 = sz1 + (sin(nel2)*s2);
////////////////////////
indx = indx + 1;
/////////////////////////////////////////////////data clock set
data=data++[[x,y,z]];
};
s1=(s1-1).wrap(0.1,1000);
s2=10;
coordinates=coordinates++data;
//view.refresh;
(1/32).wait;
}}).play(AppClock);

////////////////////////window and plotter..
window = Window.new("plotnest1", Rect(40, 40, ssize, ssize)).front;
view = UserView.new(window, Rect(0, 0, ssize, ssize)).background_(Color.black);
plot0 = ScatterView3d(view, Rect(0, 0, ssize, ssize), coordinates, [ssize.neg, ssize].asSpec);
////////////////////////
plot0.drawMethod = \fillRect;
plot0.symbolColor = Color.white;
plot0.symbolSize = 1.5;
plot0.background = Color.black;
////////////////////////
Routine({loop{
{
plot0.data=coordinates;
axis = axis + 0.05;
plot0.rot(axis, axis, axis);
view.refresh;
}.defer;
(1/16).wait;
 }
}).play(AppClock);
////////////////////////
}.defer)
