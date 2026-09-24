\version "2.26.0"

% A wordless sing-along voice for Dissolve (Sugar Water), in baritone range.
% It runs bar for bar with sugar_water.ly, so its MIDI lines up with the game track.
% Each section layers on the flute a different way: A doubles the flute two octaves
% down, its repeat sings a second voice a sixth under the flute, the bridge moves
% while the flute holds, and the breakdown answers beside the glockenspiel.

\header { title = "Dissolve: voice" subtitle = "Sugar Water, for baritone" composer = "Opus 5.5" tagline = ##f }

meter = { \time 4/4 \tempo 4 = 100 }
global = { \meter \key a \major }

% Spelled :13.11 so the 13 chords print as 13, not 9 add13. Only the printed score has chord names.
harmony = \chordmode {
  \set chordChanges = ##t
  a2:maj9 fis:m9 b:m9 e:13.11 a:maj9 fis:m9 b:m9 e:7.9-
  \repeat unfold 2 {
    a1:maj9 a:maj9 cis2:m9 fis:13.11 b:m9 e:13.11 b1:m9 e:13.11 cis2:m9 fis:13.11 b:m9 e:13.11
    a1:maj9 a:13.11 d:maj9 d2:m6 g:13.11 cis:m9 fis:13.11 b:m9 e:13.11 a:maj9 fis:m9 b:m9 e:13.11
  }
  d1:maj9 d2:m9 g:13.11 cis1:m9 fis:13.11 b:m9 e:13.11 cis2:m9 fis:13.11 b:m9 e:13.11
  d1:maj9 d2:m9 g:13.11 cis1:m9 fis:13.11 f:maj9 e2:7sus4 e:13.11 a:maj9 fis:m9 b:m9 e:13.11
  \repeat unfold 4 { a2:maj9 fis:m9 b:m9 e:13.11 }
  d2:maj9 d:m6 cis:m9 fis:13.11 b1:m9 b2:m9 e:7.9-
}

% The flute's A melody, two octaves down.
voiceA = {
  r8 cis16 e gis8. b16~ b4 a8 e8 |
  fis8. e16~ e8 cis8 b,4 r8. cis16 |
  e8. gis16~ gis8 b8 ais8. fis16~ fis8 e8 |
  d8. cis16~ cis8 b,8 gis,8. b,16 d8 e8 |
  fis8. a16~ a4 fis8. d16~ d8 cis8 |
  b,4 r8 gis,16 b, d8 e8 fis8 gis8 |
  b8. gis16~ gis8 e8 ais8. fis16~ fis8 cis8 |
  d4 cis8 b,8 gis,4 r8 e8 |
  r8 cis16 e gis8. b16~ b4 cis'8 b8 |
  a8. g16~ g8 fis8 e4 r8 cis16 d |
  e8. fis16~ fis4 a8 fis8 e8 d8 |
  f8. e16~ e8 d8 b,8. d16~ d8 f8 |
  gis8. e16~ e8 cis8 ais,8. cis16~ cis8 e8 |
  d8. fis16~ fis8 a8 gis8. e16~ e8 d8 |
  cis4. e8~ e8 cis8 a,8 cis8 |
  b,8. cis16~ cis8 d8 e8 r8 r4 |
}
% A second voice on the flute's rhythm, mostly a sixth under it, moved to a chord tone
% wherever the plain sixth would clash with the piano.
voiceATag = {
  r8 e16 gis b8. cis'16~ cis'4 cis'8 gis8 |
  a8. gis16~ gis8 e8~ e4 r8. e16 |
  gis8. b16~ b8 e'8 cis'8. ais16~ ais8 gis8 |
  fis8. e16~ e8 d8 b,8. d16 fis8 gis8 |
  a8. d'16~ d'4 a8. fis16~ fis8 e8 |
  d4 r8 b,16 d fis8 gis b d' |
  e'8. b16~ b8 gis8 cis'8. ais16~ ais8 e8 |
  fis4 e8 d8 b,4 r8 gis8 |
  r8 e16 gis b8. cis'16~ cis'4 e'8 cis'8 |
  cis'8. b16~ b8 a8 g4 r8 e16 a |
  fis8. a16~ a4 cis'8 a a fis |
  a4. f8 d8. f16~ f8 a8 |
  b8. gis16~ gis8 e8 cis8. e16~ e8 gis8 |
  fis8. a16~ a8 d'8 b8. gis16~ gis8 fis8 |
  cis'8. b16~ b8 gis8 e'8. cis'16~ cis'8 e8 |
  a8 b fis e d8. b,16~ b,4 |
}
% The flute climbs through each pickup alone; the voice enters on its long note and
% falls by half steps through the guide tones, C sharp, B, A sharp, A, G sharp.
voiceBFront = {
  r4 r8. cis'16~ cis'2 |
  r2 b2~ |
  b4.~ b16 gis16~ gis4 r16 gis fis e~ |
  e2 ais8 cis' ais4 |
}
voiceB = {
  \voiceBFront
  r4 r8. a16~ a2 |
  r4 r8. gis16~ gis4 b8 d'8 |
  cis'2 e'2 |
  r2 d'2 |
  \voiceBFront
  c'2 a2~ |
  a4. e8 d2 |
  e8. gis16~ gis8 cis'8 b8. a16~ a8 e8 |
  fis8 e d4 b,4 r4 |
}
% The flute calls alone; the voice answers with the glockenspiel, a tenth under it.
voiceBreak = {
  R1*2
  r4 a8. b16~ b8 fis8 cis4 |
  r4 r8 b,16 d fis8 gis8~ gis4 |
  R1*2
  r4 cis'8. a16~ a8 fis8 e4 |
  b8 a gis fis e4 d8 r8 |
}
voiceOutro = {
  a8. cis'16~ cis'8 a8 a8. f16~ f8 d8 |
  gis8. b16~ b8 e'8 cis'8. ais16~ ais8 gis8 |
  fis2 e4 d4 |
  b,8. d16~ d8 fis8 gis4 r4 |
}

voice = {
  \global \clef "treble_8" <>\mf
  R1*4
  \mark \default <>^\markup \italic "the tune, with the flute" \voiceA
  \mark \default <>^\markup \italic "harmony under the flute" \voiceATag
  \mark \default <>^\markup \italic "counter-melody" \voiceB
  \mark \default <>^\markup \italic "answer with the glockenspiel" \voiceBreak
  \mark \default <>^\markup \italic "harmony under the flute" \voiceOutro
}

syllablesA = \lyricmode {
  la ia la iá la ô ô la ia ô la
  ia la ia ô la ia ô la ia la ia la iá
  la iá la ia ô ô la ia la ia la ia
  iá la ia ô la ia ô la ia iá la
  la ia la iá la ô ô la ia ô la ia
  iá ô la ia la ia ô la ia ô la ia
  iá la ia ô la ia ô la ia ô la ia
  ô la ia la ia la ia la iá
}
syllablesATag = \lyricmode {
  la ia la iá la ô ô la iá la
  ia la ia ô la ia ô la ia la ia la iá
  la iá la ia ô ô la ia la ia la ia
  iá la ia ô la ia ô la ia iá la
  la ia la iá la ô ô la ia ô la ia
  iá ô la ia la ia ô ia ô la ia
  iá la ia ô la ia ô la ia ô la ia
  iá la ia ô la ia la ia la ia la ô
}
syllablesBFront = \lyricmode { Ô ô iá la ia ô la ia ô }
syllablesB = \lyricmode {
  \syllablesBFront
  Ô ô la ia ô iá ô
  \syllablesBFront
  ô iá la ô iá la ia ô la ia la ia la ô
}
syllablesBreak = \lyricmode {
  la ia la ô la ia la iá
  la ia la ô la ia la ia la ô
}
syllablesOutro = \lyricmode {
  ô la ia ô la ia ia la ia ô la ia ô la ia la ia la ô
}

\score {
  <<
    \new ChordNames \harmony
    \new Staff \with { instrumentName = "Voice" }
      { \new Voice = "voice" \voice }
    \new Lyrics \lyricsto "voice" {
      \syllablesA \syllablesATag \syllablesB \syllablesBreak \syllablesOutro
    }
  >>
  \layout { }
}
% MIDI performs chord names, so the guide's MIDI is the voice alone.
\score {
  \new Staff \with { midiInstrument = "voice oohs" } \voice
  \midi { }
}
