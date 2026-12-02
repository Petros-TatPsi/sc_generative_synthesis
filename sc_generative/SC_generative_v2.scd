
(
s.options.memSize=8192*16; s.options.numWireBufs = 64*4; s.options.maxNodes = 1024*2;
s.options.numOutputBusChannels=6; s.options.sampleRate = 44100;
//ServerOptions.inDevices;s.options.device= ("ASIO : ASIO4ALL t2");s.options.numInputBusChannels=2;
//s.recChannels=2;s.recHeaderFormat="aiff"s.rec;SampleFormat="intemper6"
);

(
s.waitForBoot{
//s.scope;
s.meter;
//s.freqscope;
//s.makeGui(w);
(
Tdef(\s1, {
(~n=1.neg;
~array=28.collect{var set;~n=~n+1; set=2.pow(~n/56);
((cos(pi/set) * cos(0.5pi/set))*(sin(pi/set) * cos(0.5pi/set))*(sin((0.5pi/set))))};
~bufferSize = 2048*4; ~signalSize = 1024*4);
(~nr=1.neg;~arrayr=496.collect{var set;~nr=~nr+1; set=2.pow(~nr/992);
((cos(pi/set) * cos(0.5pi/set))*(sin(pi/set) * cos(0.5pi/set))*(sin((0.5pi/set))))};
~bufferSizer = 2048*8; ~signalSizer = 1024*8);
Buffer.freeAll;
( ~wp= Buffer.alloc(s,~bufferSize);
{var signal, wt, ph=[0.5pi];  signal=Signal.sineFill(~signalSize,~array,ph);  wt = signal.asWavetable;
~wp.loadCollection(wt);
////////// signal.plot;
}.value;);0.01.wait;
( ~w= Buffer.alloc(s,~bufferSizer);
{var signal, wt, ph=[0pi];  signal=Signal.sineFill(~signalSizer,~arrayr,ph);  wt = signal.asWavetable;
~w.loadCollection(wt);
// signal.plot;
}.value;);0.01.wait;

///////////////capacitance
(
(~gold = (2pi - (2pi / ((1 + 5.sqrt) / 2))); ~silver = (2pi - (2pi / ((1 + 2.sqrt)))));
~count=512; thisThread.randSeed = 1923;
~a=~count.collect{var n=0; n=(n+~silver).wrap(pi.neg,pi)}; ~b=~count.collect{var n=0; n=(n+~gold).wrap(0.5pi.neg,0.5pi)};
~theta=~count.collect{|i| ~a.[i]}; ~phi=~count.collect{|i| ~b.[i]};
({
var n = 1024;
~idx = Array.fill(n, { |i| ((i / (n - 1)).linexp(0, 1, 50, 1) - 1).round.asInteger});
~idx1 = Array.fill(n, { |i| ((i / (n - 1)).linexp(0, 1, 500, 1) - 1).round.asInteger});
}.defer;
(~idx=~idx++~idx.reverse; ~idx1=~idx1++~idx1.reverse;
~s1=Pseq(~idx,inf).asStream; ~s2=Pseq(~idx1,inf).asStream));
)
({
var data = [], window, view, plot0, graph, run=true, ssize=1000, indx=0, polytope=128, axis = 0,k=0;
var g=(2pi - (2pi / ((1 + 5.sqrt) / 2))), s=(2pi - (2pi / ((1 + 2.sqrt)))), cv_temp=992, radia=1, cx,cy,cz;
var theta, phi, az, el, x, y, z, space=0.5pi, mx, my, cth, cel, sth, sel, control, angle=0.5pi, t1,t2,t3,set,rset;
var sx1, sy1, sz1, s1, naz1, nel1, sx2, sy2, sz2, s2, naz2, nel2, coordinates=[],s0=(ssize/2),set1 ,set2;
var m1=k, n1=(k+1), m2=(k+2), n2=(k+3), m3=(k+3), n3=(k+4), sound_data;

Routine({loop{
k=0;m1=k;n1=(k+0);m2=(k+1);n2=(k+1);m3=(k+2);n3=(k+2);
s1 = ~s1.next;s2 =	~s2.next;
s1=(s1+0.999.rand2);s2=(s2+1.999.rand2);
indx=0;data=[];coordinates=[];~note_data=[];
polytope.do{
theta = ~theta.[indx.wrap(0,0)];
phi = ~phi.[indx.wrap(0,0)];
az = theta; el = phi;
//////////////////////////////////////////////////
//cth = ((m * cos(az)) + cos(m * az));cel = ((n * cos(el)) + cos(n * el));
//sth = ((m * sin(az)) + sin(m * az));sel = ((n * sin(el)) + sin(n * el));
set = (((Complex(cos(az*m1),cos(az*m1)).rho * Complex(cos(el*n1),cos(el*n1)).rho)) +
		((Complex(sin(az*m1),cos(az*m1)).rho * Complex(cos(el*n1),cos(el*n1)).rho)) +
		(Complex(sin(el*n1),sin(el*n1)).rho))/2.sqrt;
x = ((cos(az)*cos(el)) * 1) * s0;
y = ((sin(az)*cos(el)) * 1) * s0;
z = (sin(el)*set) * 1;
//////////////////////////////////////////sat
naz1= (az + pi.rand2);
nel1= (el + 0.5pi.rand2);
set1 = (((Complex(cos(naz1*m2),cos(naz1*m2)).rho * Complex(cos(nel1*n2),cos(nel1*n2)).rho)) +
((Complex(sin(naz1*m2),cos(naz1*m2)).rho * Complex(cos(nel1*n2),cos(nel1*n2)).rho)) +
(Complex(sin(nel1*n2),sin(nel1*n2)).rho))/2.sqrt;
sx1 = x + (cos(naz1)*cos(nel1)*s1*set1);
sy1 = y + (sin(naz1)*cos(nel1)*s1*set1);
sz1 = z + (sin(nel1)*s1*set1);
naz2= (naz1 + pi.rand2);
nel2= (nel1 + 0.5pi.rand2);
set2 = (((Complex(cos(naz2*m3),cos(naz2*m3)).rho * Complex(cos(nel2*n3),cos(nel2*n3)).rho)) +
((Complex(sin(naz2*m3),cos(naz2*m3)).rho * Complex(cos(nel2*n3),cos(nel2*n3)).rho)) +
(Complex(sin(nel2*n3),sin(nel2*n3)).rho))/2.sqrt;
sx2 = sx1 + (cos(naz2)*cos(nel2)*s2*set2);
sy2 = sy1 + (sin(naz2)*cos(nel2)*s2*set2);
sz2 = sz1 + (sin(nel2)*s2*set2);
//sx2 = sx2.clip2(s0/2);
//sy2 = sy2.clip2(s0/2);
//sz2 = sz2.clip2(s0/2);

indx = indx + 1;
data=data++[[sx2,sy2,sz2]];
~note_data=~note_data++([[sx2,sy2,sz2]] / 1000);
};
coordinates=coordinates++data;
~scset=(~note_data.[polytope.rand]).abs.round(1).asInteger;
(1/16).wait;
}}).play(AppClock);
window = Window.new("plotnest1", Rect(40, 40, ssize, ssize)).front;
view = UserView.new(window, Rect(0, 0, ssize, ssize)).background_(Color.black);
plot0 = ScatterView3d(view, Rect(0, 0, ssize, ssize), coordinates, [ssize.neg, ssize].asSpec);
plot0.drawMethod = \fillRect;plot0.symbolColor = Color.white;
plot0.symbolSize = 2;plot0.background = Color.black;
Routine({loop{
plot0.data=coordinates;
axis = axis + (pi/128);plot0.rot(axis, axis, axis);view.refresh;(1/16).wait;}
}).play(AppClock)
}.defer);

0.1.wait;

////////////////synth
(
SynthDef(\auto_sdf, {

arg  ton=1, gain=0.25, angle=0, decay=3, mix=1, m=1, spread=2, scaler=1,
		radia=1, fund=440, level=1,  shaper=0.01,
		expansion=2, pulse_spread=0.01, filter=1;

var sigx=0, sigy=0, sigz=0, polytope=3;
var pulse=0, return=0, amount=12, cv_temp=16256;
var sig, ph, amp, theta, phi, revma, tone, wave, pulseph;
var x, y, z, temper, klang, env, bound, control, coordinate;
var freq, fundamental, pulsor_x, pulsor_y, n, mx, my, tx, ty ,tz, set;
var az, el, theta, phi, spot;
var out1 = NamedControl.kr(\out1, [0,1,2]); out2 = NamedControl.kr(\out1, [0,1,5]);
var wrappedOut = { |busArray, signalArray|  [busArray, signalArray].flop.do { |pair| Out.ar(pair[0], pair[1])}};

fundamental=(fund); bound = ([1, 1, 1].normalizeSum.sqrt * expansion).[0];
klang =  (2.pow(ton  / 12) * scaler); freq = (fundamental * klang); n= (m+1);
control = exp(Complex(0,1)*angle); mx = control.real; my = control.imag;
env = (0 + EnvGen.ar(Env.perc((decay/128), decay, level:(1 * level), curve:4.neg), levelScale:polytope.reciprocal, doneAction:2));
polytope.do{

spot=~count.rand;
theta = ~theta.[spot];
phi = ~phi.[spot];
az = (mx*theta);el = (my*phi);
set = (((Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
((Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
(Complex(sin(el*n),sin(el*n)).rho));

coordinate=~note_data.[spot];
x = (coordinate.[0] * set);
y = (coordinate.[1] * set);
z = (coordinate.[2] * set);
tx = 2.pow((x * (cv_temp - radia)).round(1) / cv_temp);
ty = 2.pow((y * (cv_temp - radia)).round(1) / cv_temp);
tz = 2.pow((z * (cv_temp - radia)).round(1) / cv_temp);
temper = (tx * ty * tz);  tone = (freq * temper);
amp = (klang.reciprocal * temper.reciprocal);

ph = (pi  * temper);
pulseph = ph;
pulseph = (pulseph + (pi / polytope));
amount.do{
pulseph=(pulseph + (pi / amount)).wrap2(pi);  pulse=(pulse+(Osc.ar(~w.bufnum,tone, phase:pulseph, mul:amp).fold2(shaper)))};
wave = BPF.ar(pulse, tone, filter, filter.sqrt.reciprocal * shaper.sqrt.reciprocal);

revma = (pulse.fold2(pulse_spread) + (1 + amp));
sig = ((revma * gain) * wave);
sigx = (sigx + (sig * (x * (Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho))));
sigy = (sigy + (sig * (y * (Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho))));
sigz = (sigz + (sig * (z * (Complex(sin(el*n),sin(el*n)).rho))));
return = return +1;
};

wrappedOut.value(out1,PanAz.ar(3,LeakDC.ar(FreeVerb.ar(sigx.fold2(bound), mix, tx.wrap(0,1)), mul:env), pos:(x).wrap2(1), width: spread));
wrappedOut.value(out2,PanAz.ar(3,LeakDC.ar(FreeVerb.ar(sigy.fold2(bound), mix, ty.wrap(0,1)), mul:env), pos:(y).wrap2(1), width: spread));
wrappedOut.value(out3,PanAz.ar(3,LeakDC.ar(FreeVerb.ar(sigz.fold2(bound), mix, tz.wrap(0,1)), mul:env), pos:(z).wrap2(1), width: spread));
}).add;
);

 0.1.wait;

(
~spread =2;
~stream=(44100/512);////for wave set 1024
~rate_r = 1;
~rate_l = 1;
~spin_r = 0pi;
~spin_l = 0pi;
~mix=0.1;
~tone=0;
~space = 0.5pi;  //////////////////////////////////////////////////////////////////////////spin wrap
~ofset = 0.001pi;  //////////////////////////////////////////////////////////////////////////spin osc
~angle_r = 0.1pi;  //////////////////////////////////////////////////////////////////////////spin agnle/////tune
~angle_l = 0.1pi;  //////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////tonal////////////////////////////////////////////////
~fund = ((~stream *2) * (9/8));    ///////tune//////////////////////////////////////////////////////////////////////////fundamental
~radia = (496*2);  ////////////////////////////////////////////////////////////////////////// tone diviance
~m = 1;  ////////////////////////////////////////////////////////////////////////// theta harmonic
///////////////////////////////////////////////////////////////////////////////amp///////////////////////////////////////////
~gain_r = 1;  //////////////////////////////////////////////////////////////////////////gainright
~gain_l = 1;  //////////////////////////////////////////////////////////////////////////gainleft
~level =1;  //////////////////////////////////////////////////////////////////////////gain
///////////////////////////////////////////////////////////////folds///////////////////////////////////////////////////////////
~expansion = 1;  //////////////////////////////////////////////////////////////////////////spat fold all
~pulse_spread_r = 0.01;  //////////////////////////////////////////////////////////////////////////current widthlright
~pulse_spread_l = 0.01;  //////////////////////////////////////////////////////////////////////////current widthleft
~shaper = 0.01;  //////////////////////////////////////////////////////////////////////////waveshaperfold
~filter_r = 0.01;  //////////////////////////////////////////////////////////////////////////osc resonanceright
~filter_l= 0.01;  //////////////////////////////////////////////////////////////////////////osc resoananceleft
///////////////////////////////////////////////////////////////env///////////////////////////////////////////////////////////
~decay_r = 1;  //////////////////////////////////////////////////////////////////////////env all decayright
~decay_l = 1;  //////////////////////////////////////////////////////////////////////////env all decayleft
///////////////////////////////////////////////////////////////tempral//////////////////////////////////////////////////////////
~tempo = 1;    ///////////////low value is fast////////////////////tempo all
);

(
(
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////right hand////////////////////
~eventR = Pdef(\auto_pdf1,
Pbind(\instrument, \auto_sdf,
		\dur, Pfunc{~rate_r},
		\out1, Pn(Pshuf([0,1,2], 1), inf).clump(3).collect([_]),
		\out2, Pn(Pshuf([0,1,2], 1), inf).clump(3).collect([_]),
		\out3, Pn(Pshuf([0,1,2], 1), inf).clump(3).collect([_]),
		\spread, Pfunc{~spread},
		\fund, Pfunc{~fund},
		\level, Pfunc{~level},
		\scaler,1,
		\mix, Pfunc{~mix},
        \ton, Pseq([2, 7,10,10,12,12,10,10,12,12,10,10, 9, 9, 7, 7],inf),
		\angle, Pfunc{~spin_r},
		\decay, Pfunc{~decay_r},
		\gain,Pfunc{~gain_r},
		\space, Pfunc{~space},
		\m, Pfunc{~m},
		\filter, Pfunc{~filter_r},
		\radia, Pfunc{~radia},
		\shaper, Pfunc{~shaper},
		\expansion, Pfunc{~expansion},
		\pulse_spread, Pfunc{~pulse_spread_r}
))
);
(
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////left hand////////////////////
~eventL = Pdef(\auto_pdf2,
Pbind(\instrument, \auto_sdf,
		\dur, Pfunc{~rate_l},
		\out1, Pn(Pshuf([0,1,2], 1), inf).clump(3).collect([_]),
		\out2, Pn(Pshuf([0,1,2], 1), inf).clump(3).collect([_]),
		\out3, Pn(Pshuf([0,1,2], 1), inf).clump(3).collect([_]),
		\spread, Pfunc{~spread},
		\fund,Pfunc{~fund},
		\level, Pfunc{~level},
		\scaler,(1/2),
		\mix, Pfunc{~mix},
		\ton, Pseq([5.neg, 2.neg, 2],inf),
		\angle, Pfunc{~spin_l},
		\decay, Pfunc{~decay_l},
		\gain, Pfunc{~gain_l},
		\space, Pfunc{~space},
		\m, Pfunc{~m},
		\filter, Pfunc{~filter_l},
		\radia, Pfunc{~radia},
		\shaper, Pfunc{~shaper},
		\expansion, Pfunc{~expansion},
		\pulse_spread, Pfunc{~pulse_spread_l}
);
)));
0.1.wait;
(
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////event stream routine////////////////////
((
~tseq = Pseq([1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/2],inf).asStream;///////////////////time signature///////////////////
~tseq_l = Pseq([1/4],inf).asStream;

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
~stream_s = Routine({loop{
~rate_r =( ~tseq.next * ~tempo);
~rate_l = ( ~tseq_l.next * ~tempo);
(~tseq.next * ~tempo).wait;
}});
);
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////stream routine////////////////////
(
~stream_e = Routine({loop{
thisThread.randSeed = 1923;
~spin_r = (~angle_r + ~ofset.rand2);
~spin_l = (~angle_l + ~ofset.rand2);
(64.reciprocal).wait;
}});
);
~stream_s.play;
~stream_e.play
);
~eventR.play;
~eventL.play;
);
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////MIDI////////////////////////////////////////
(MIDIClient.init;  MIDIIn.connect;
//MIDIFunc.trace(true);

(MIDIdef.cc(\knob0, {|val, num, chan|
var tempo;
tempo = val.linlin(0, 127, (~stream/256), (~stream/16));
tempo.postln;
~tempo = tempo}, 0));

(MIDIdef.cc(\knob1, {|val, num, chan|
var hz, state;
state = val.linlin(0, 127, (992*1).neg, (992*4));
hz = 2.pow(state/992);
hz.postln;
~fund = (~stream * hz)}, 1));

(MIDIdef.cc(\knob2, {|val, num, chan|
var dur, state;
dur = val.linlin(0, 127, (16256*0).neg, (16256*4));
state = 2.pow(dur/16256);
state.postln;
~decay_r = state}, 2));

(MIDIdef.cc(\knob3, {|val, num, chan|
var dur, state;
dur = val.linlin(0, 127, (16256*0).neg, (16256*4));
state = 2.pow(dur/16256);
state.postln;
~decay_l = state}, 3));

(MIDIdef.cc(\knob4, {|val, num, chan|
var level,state;
level = val.linlin(0, 127, (16256*5).neg, (16256*4));
state = 2.pow(level/16256);
state.postln;
~level = state}, 4));

(MIDIdef.cc(\knob5, {|val, num, chan|
var tone;
tone = val.linlin(0, 127, 0, 16255).round(1).asInteger;
tone.postln;
~radia = tone}, 5));

(MIDIdef.cc(\knob6, {|val, num, chan|
var thetac;
thetac = val.linlin(0, 127, pi.neg, pi);
thetac.postln;
~angle_r = thetac;
~angle_l = thetac	}, 6));

(MIDIdef.cc(\knob7, {|val, num, chan|
var harm;
harm = val.linlin(0, 127, 0, 32).round(1).asInteger;
harm.postln;
~m=harm}, 7));

(MIDIdef.cc(\knob8, {|val, num, chan|
var spat;
spat = val.linlin(0, 127, 0.001pi, 2pi);
spat.postln;
~space = spat}, 8));

(MIDIdef.cc(\knob9, {|val, num, chan|
var verb;
verb = val.linlin(0, 127, 0.0001, 1);
verb.postln;
~mix = verb}, 9));

(MIDIdef.cc(\knob10, {|val, num, chan|
var drive,state;
drive = val.linlin(0, 127, (16256*3).neg, (16256*1));
state = 	2.pow(drive/16256);
state.postln;
~expansion = state}, 10));

(MIDIdef.cc(\knob11, {|val, num, chan|
var shape,state;
shape = val.linlin(0, 127, (16256*8).neg, (16256*0));
state = 	2.pow(shape/16256);
state.postln;
~shaper = state}, 11));

(MIDIdef.cc(\knob12, {|val, num, chan|
var res,state;
res = val.linlin(0, 127, (16256*10).neg, (16256*3));
state = 	2.pow(res/16256);
state.postln;
~filter_r = state;
~filter_l = state}, 12));


(MIDIdef.cc(\knob13, {|val, num, chan|
var dcn,state;
dcn = val.linlin(0, 127, (16256*8).neg, (16256*0));
state = 	2.pow(dcn/16256);
state.postln;
~pulse_spread_r = state;
~pulse_spread_l = state}, 13));

(MIDIdef.cc(\knob14, {|val, num, chan|
var gain, theta;
theta = val.linlin(0, 127, 0, 0.5pi);
gain = exp(Complex(0,1) * theta);
theta.postln;
~gain_r = ((gain.real * 1) + 0.0001);
~gain_l = ((gain.imag * 1) + 0.0001)}, 14));

(MIDIdef.cc(\knob15, {|val, num, chan|
var div;
div = val.linlin(0, 127, 0.001pi, pi);
div.postln;
~ofset = div}, 15));


(MIDIdef.cc(\knob16, {|val, num, chan|
var range;
range = val.linlin(0, 127,1, 4);
range.postln;
~spread = range}, 16));
);

(MIDIdef.noteOn(\pad0, {|vel, nn, chan, src, key|
var ton, gate_r, gate_l, a1, a2 ,a3;
ton = (nn - 0);
}));

/*(MIDIdef(\pad1, {|val, num, chan, sec|
var ton;
if(val > 0, ~eventL.play; ~eventR.play);
ton.postln}, 33));*/
});
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////init////////////////////
Tdef(\s1).play);
})

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////pattern settings////////////////////
~eventL.pause;
~eventR.pause;
~eventR.stop;
~eventL.stop;
~stream_s.pause;
~stream_s.stop;
~stream_e.pause;
~stream_e.stop;
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////recorder////////////////////
//record duration of buffer file
s.record(numChannels:6);


///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////perfect number generator////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
/*(~primes=[2,3,5,7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71];
({
var n=1.neg,c;
	~ps=8.collect{n=n+1; c=(2.pow(~primes.[n])-1).asInteger;
		if(c.isPrime,2.pow(~primes.[n]-1)*(2.pow(~primes.[n])-1),nil)}.reject(_.isNil);
	~ps.asFloat;
}.value)
);*/
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////tonal simplex////////////////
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
////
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



