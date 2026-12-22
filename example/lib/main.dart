import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:parse_plist/parse_plist.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            useMaterial3: true, colorSchemeSeed: const Color(0xff3155b8)),
        home: const Inspector(),
      );
}

class Inspector extends StatefulWidget {
  const Inspector({super.key});
  @override
  State<Inspector> createState() => _InspectorState();
}

class _InspectorState extends State<Inspector> {
  final parser = ParsePlist();
  final input = TextEditingController(
      text:
          '<plist version="1.0"><array><string>Hello</string><true/></array></plist>');
  String output = '';
  String title = '';
  int revision = 0;
  @override
  void initState() {
    super.initState();
    show('XML', 'assets/sample.plist');
  }

  Future<void> show(String label, [String? asset]) async {
    final id = ++revision;
    try {
      final value = asset == null
          ? parser.parseXml(input.text)
          : await parser.parseAsset(asset);
      if (!mounted || id != revision) return;
      final json = JsonEncoder.withIndent(
              '  ', (v) => v is DateTime ? v.toIso8601String() : v.toString())
          .convert(value);
      setState(() {
        title = label;
        output = json;
      });
    } catch (e) {
      if (mounted && id == revision) {
        setState(() {
          title = '解析失败';
          output = e.toString();
        });
      }
    }
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Plist 解析器')),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(padding: const EdgeInsets.all(20), children: [
                Wrap(spacing: 10, children: [
                  OutlinedButton(
                      onPressed: () => show('XML', 'assets/sample.plist'),
                      child: const Text('XML 示例')),
                  OutlinedButton(
                      onPressed: () =>
                          show('Binary', 'assets/sample.binary.plist'),
                      child: const Text('二进制示例')),
                ]),
                const SizedBox(height: 20),
                TextField(
                    controller: input,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(
                        labelText: '粘贴 XML', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                FilledButton(
                    onPressed: () => show('XML 输入'),
                    child: const Text('解析 XML')),
                Row(children: [
                  Expanded(
                      child: Text(title,
                          style: Theme.of(context).textTheme.titleLarge)),
                  IconButton(
                      tooltip: '复制结果',
                      onPressed: () =>
                          Clipboard.setData(ClipboardData(text: output)),
                      icon: const Icon(Icons.copy))
                ]),
                Card(
                    child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: SelectableText(output,
                            style: const TextStyle(fontFamily: 'monospace')))),
              ]))));
}
