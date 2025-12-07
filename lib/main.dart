import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const BakeryApp());
}

class BakeryApp extends StatelessWidget {
  const BakeryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Bakery Algorithm Simulation",
      home: BakeryHome(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class BakeryHome extends StatefulWidget {
  @override
  State<BakeryHome> createState() => _BakeryHomeState();
}

class _BakeryHomeState extends State<BakeryHome> {
  static const int n = 5; // number of processes
  List<bool> choosing = List.filled(n, false);
  List<int> number = List.filled(n, 0);
  int sharedCounter = 0;

  List<String> logs = [];
  bool running = false;

  void log(String msg) {
    setState(() {
      logs.add(msg);
    });
  }

  Future<void> startSimulation() async {
    if (running) return;
    running = true;
    logs.clear();
    sharedCounter = 0;

    List<Future> futures = [];

    for (int i = 0; i < n; i++) {
      futures.add(runProcess(i));
    }

    await Future.wait(futures);
    running = false;

    log("Simulation complete.");
  }

  Future<void> runProcess(int i) async {
    Random rnd = Random();

    for (int k = 0; k < 3; k++) {
      // ENTRY SECTION
      choosing[i] = true;
      number[i] = 1 + number.reduce(max);
      choosing[i] = false;

      for (int j = 0; j < n; j++) {
        while (choosing[j]) {
          await Future.delayed(const Duration(milliseconds: 1));
        }

        while (number[j] != 0 &&
            ((number[j] < number[i]) ||
                (number[j] == number[i] && j < i))) {
          await Future.delayed(const Duration(milliseconds: 1));
        }
      }

      // CRITICAL SECTION
      log("Process $i ENTERED critical section.");
      int temp = sharedCounter;
      await Future.delayed(Duration(milliseconds: 50 + rnd.nextInt(100)));
      sharedCounter = temp + 1;
      log("Process $i EXITED critical section. Counter = $sharedCounter");

      // EXIT SECTION
      number[i] = 0;

      // Rest section (simulate doing other work)
      await Future.delayed(Duration(milliseconds: 50 + rnd.nextInt(200)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lamport's Bakery Algorithm"),
        backgroundColor: Colors.amber,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: startSimulation,
            child: const Text("Start Simulation"),
          ),
          const SizedBox(height: 10),
          Text("Shared Counter: $sharedCounter",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: logs.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: Text(logs[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}