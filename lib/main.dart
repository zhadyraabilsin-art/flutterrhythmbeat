import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const BeatSequencerApp());
}

class BeatSequencerApp extends StatelessWidget {
  const BeatSequencerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rhythm Beat Sequencer',
      theme: ThemeData.dark(useMaterial3: true),
      home: const SequencerScreen(),
    );
  }
}

class SequencerScreen extends StatefulWidget {
  const SequencerScreen({super.key});

  @override
  State<SequencerScreen> createState() => _SequencerScreenState();
}

class _SequencerScreenState extends State<SequencerScreen> {
  static const int steps = 16;
  static const List<String> trackNames = ['KICK', 'SNARE', 'HI-HAT', 'SYNTH'];
  static const List<Color> trackColors = [
    Colors.pinkAccent,
    Colors.cyanAccent,
    Colors.amberAccent,
    Colors.purpleAccent,
  ];

  late List<List<bool>> _grid;
  int _currentStep = -1;
  bool _isPlaying = false;
  double _bpm = 122;
  Timer? _timer;
  final List<double> _pulseLevels = [0, 0, 0, 0];

  @override
  void initState() {
    super.initState();
    _loadPreset('House');
  }

  void _loadPreset(String name) {
    final next = List.generate(4, (_) => List.filled(steps, false));
    if (name == 'House') {
      for (int i in [0, 4, 8, 12]) {
        next[0][i] = true; // Kick
      }
      for (int i in [4, 12]) {
        next[1][i] = true; // Snare
      }
      for (int i in [2, 6, 10, 14]) {
        next[2][i] = true; // Hi-hat
      }
      for (int i in [0, 3, 7, 10, 14]) {
        next[3][i] = true; // Synth
      }
    } else if (name == 'Trap') {
      for (int i in [0, 6, 10]) {
        next[0][i] = true;
      }
      for (int i in [4, 12]) {
        next[1][i] = true;
      }
      for (int i = 0; i < steps; i++) {
        next[2][i] = true;
      }
      for (int i in [0, 7, 11]) {
        next[3][i] = true;
      }
    } else if (name == 'Techno') {
      for (int i in [0, 4, 8, 12]) {
        next[0][i] = true;
      }
      for (int i in [2, 6, 10, 14]) {
        next[2][i] = true;
      }
      for (int i in [1, 3, 5, 9, 11, 13, 15]) {
        next[3][i] = true;
      }
    }
    setState(() => _grid = next);
  }

  void _togglePlay() {
    if (_isPlaying) {
      _stopSequencer();
    } else {
      _startSequencer();
    }
  }

  void _startSequencer() {
    _timer?.cancel();
    setState(() => _isPlaying = true);
    final stepMs = (60000 / _bpm / 4).round();
    _timer = Timer.periodic(Duration(milliseconds: stepMs), (_) {
      if (!mounted || !_isPlaying) return;
      final nextStep = (_currentStep + 1) % steps;
      bool kickHit = false;
      bool otherHit = false;

      for (int t = 0; t < 4; t++) {
        if (_grid[t][nextStep]) {
          _pulseLevels[t] = 1.0;
          if (t == 0) {
            kickHit = true;
          } else {
            otherHit = true;
          }
        } else {
          _pulseLevels[t] = (_pulseLevels[t] - 0.35).clamp(0.0, 1.0);
        }
      }

      if (kickHit) {
        HapticFeedback.mediumImpact();
      } else if (otherHit) {
        HapticFeedback.selectionClick();
      }

      setState(() => _currentStep = nextStep);
    });
  }

  void _stopSequencer() {
    _timer?.cancel();
    setState(() {
      _isPlaying = false;
      _currentStep = -1;
      for (int i = 0; i < 4; i++) {
        _pulseLevels[i] = 0.0;
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080B12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Beat Sequencer Studio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _grid = List.generate(4, (_) => List.filled(steps, false));
              });
            },
            icon: const Icon(Icons.layers_clear),
            tooltip: 'Clear Pattern',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ['House', 'Trap', 'Techno'].map((preset) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: ActionChip(
                    label: Text(preset),
                    onPressed: () => _loadPreset(preset),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: List.generate(4, (t) {
                final color = trackColors[t];
                final level = _pulseLevels[t];
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 90),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12 + level * 0.35),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: color.withValues(alpha: 0.35 + level * 0.65),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          trackNames[t],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 12 + level * 8,
                          height: 12 + level * 8,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF101522),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  children: List.generate(4, (trackIdx) {
                    final color = trackColors[trackIdx];
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: List.generate(steps, (stepIdx) {
                            final active = _grid[trackIdx][stepIdx];
                            final isPlayhead = stepIdx == _currentStep;
                            final isBeatMarker = stepIdx % 4 == 0;

                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _grid[trackIdx][stepIdx] = !active;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 1.4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? color
                                        : (isBeatMarker
                                              ? const Color(0xFF1D2538)
                                              : const Color(0xFF151B2B)),
                                    borderRadius: BorderRadius.circular(5),
                                    border: isPlayhead
                                        ? Border.all(
                                            color: Colors.white,
                                            width: 1.8,
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${_bpm.round()} BPM',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                    color: Colors.cyanAccent,
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: _bpm,
                    min: 70,
                    max: 160,
                    activeColor: Colors.cyanAccent,
                    onChanged: (v) {
                      setState(() => _bpm = v);
                      if (_isPlaying) _startSequencer();
                    },
                  ),
                ),
                FilledButton.icon(
                  onPressed: _togglePlay,
                  icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow),
                  label: Text(_isPlaying ? 'Stop' : 'Play Beat'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _isPlaying
                        ? Colors.redAccent.shade700
                        : Colors.cyanAccent,
                    foregroundColor: _isPlaying ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
