import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../logic/providers/chat_provider.dart';
import '../../logic/providers/auth_provider.dart';
import '../../data/models/message_model.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class ChatScreen extends StatefulWidget {
  final int? machineryId;

  const ChatScreen({super.key, this.machineryId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.id;
      if (userId != null) {
        final chatProvider = context.read<ChatProvider>();
        chatProvider.fetchSessions(userId);
      }
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      context.read<ChatProvider>().sendMessage(text);
      _controller.clear();
      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final authProvider = context.read<AuthProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (context.read<ChatProvider>().sessionId != null) {
              context.read<ChatProvider>().clearSession();
            } else {
              context.pop();
            }
          },
          icon: const Icon(LucideIcons.arrowLeft),
        ),
        title: const Text('AGRO INTELLIGENCE'),
        actions: [
          IconButton(
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            icon: const Icon(LucideIcons.menu),
          ),
          IconButton(
            onPressed: () {
              if (authProvider.user?.id != null) {
                chatProvider.createSession(authProvider.user!.id!);
              }
            },
            icon: const Icon(LucideIcons.plusCircle),
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: theme.primaryColor),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.messageSquare, color: Colors.white, size: 40),
                    SizedBox(height: 12),
                    Text(
                      'HISTÓRICO DE CHAT',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: chatProvider.sessions.length,
                itemBuilder: (context, index) {
                  final session = chatProvider.sessions[index];
                  final isSelected = chatProvider.sessionId == session.id;
                  return ListTile(
                    leading: Icon(
                      LucideIcons.messageCircle,
                      color: isSelected ? theme.primaryColor : null,
                      size: 20,
                    ),
                    title: Text(
                      session.title,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? theme.primaryColor : null,
                      ),
                    ),
                    subtitle: Text(
                      session.createdAt.toString().split(' ')[0],
                      style: const TextStyle(fontSize: 10),
                    ),
                    trailing: IconButton(
                      icon: const Icon(LucideIcons.trash2, size: 16),
                      onPressed: () => chatProvider.deleteSession(session.id, authProvider.user!.id!),
                    ),
                    onTap: () {
                      chatProvider.loadMessages(session.id);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      body: chatProvider.sessionId == null
          ? _buildSessionsList(context, chatProvider, authProvider, theme)
          : Column(
        children: [
          Expanded(
            child: chatProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: chatProvider.messages.length,
                    itemBuilder: (context, index) {
                      final msg = chatProvider.messages[index];
                      return _MessageBubble(message: msg);
                    },
                  ),
          ),
          if (chatProvider.isTyping)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const SizedBox(width: 8, height: 8, child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: 8),
                  Text('IA Processando...', style: theme.textTheme.labelSmall?.copyWith(color: theme.primaryColor)),
                ],
              ),
            ),
          _ChatInput(
            controller: _controller,
            onSend: _handleSend,
            enabled: chatProvider.sessionId != null,
          ),
        ],
      ),
    );
  }
  Widget _buildSessionsList(BuildContext context, ChatProvider chatProvider, AuthProvider authProvider, ThemeData theme) {
    if (chatProvider.isLoading && chatProvider.sessions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            onPressed: () {
              if (authProvider.user?.id != null) {
                chatProvider.createSession(authProvider.user!.id!);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.primaryColor,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(LucideIcons.sparkles),
            label: const Text('NOVA ANÁLISE DE IA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          ),
        ),
        Expanded(
          child: chatProvider.sessions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.messageSquare, size: 48, color: theme.dividerColor.withOpacity(0.5)),
                      const SizedBox(height: 16),
                      Text('Nenhuma sessão encontrada.', style: TextStyle(color: theme.textTheme.bodySmall?.color)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: chatProvider.sessions.length,
                  itemBuilder: (context, index) {
                    final session = chatProvider.sessions[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: CircleAvatar(
                          backgroundColor: theme.primaryColor.withOpacity(0.1),
                          child: Icon(LucideIcons.messageCircle, color: theme.primaryColor, size: 20),
                        ),
                        title: Text(session.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text(session.createdAt.toString().split(' ')[0], style: const TextStyle(fontSize: 12)),
                        trailing: IconButton(
                          icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                          onPressed: () {
                            if (authProvider.user?.id != null) {
                              chatProvider.deleteSession(session.id, authProvider.user!.id!);
                            }
                          },
                        ),
                        onTap: () {
                          chatProvider.loadMessages(session.id);
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';
    final theme = Theme.of(context);

    final textStyle = TextStyle(
      color: isUser ? Colors.white : theme.textTheme.bodyLarge?.color,
      fontWeight: isUser ? FontWeight.bold : FontWeight.normal,
    );

    String _cleanContent(String content) {
      if (isUser) return content;
      var clean = content
          .replaceAll(RegExp(r'\[CHART_START\][\s\S]*?\[CHART_END\]'), '')
          .replaceAll(RegExp(r'\[PREVISÃO_START\][\s\S]*?\[PREVISÃO_END\]'), '')
          .replaceAll(RegExp(r'\[USER_PRODUCTS_START\][\s\S]*?\[USER_PRODUCTS_END\]'), '')
          .replaceAll(RegExp(r'\[DOC_START\]\n*'), '')
          .replaceAll(RegExp(r'\n*\[DOC_END\]'), '')
          .replaceAll(RegExp(r'\[\s*PRODUCT\s*:\s*[a-zA-Z0-9_-]+\s*\]', caseSensitive: false), '')
          .replaceAll(RegExp(r'\[NAVIGATE\]\s*[\/\s]*[a-zA-Z0-9_-]+\s*\[NAVIGATE\]'), '')
          .replaceAll('GERAR_RELATORIO_PDF', '')
          .replaceAll(RegExp(r'---[\s\n]*📄 \*\*Seu relatório PDF foi gerado:\*\* \[Baixar Relatório\]\(.*?\)'), '')
          .replaceAll(RegExp(r'\n\s*\n\s*\n'), '\n\n');
      return clean.trim();
    }

    final chartRegex = RegExp(r'\[CHART_START\]([\s\S]*?)\[CHART_END\]', dotAll: true);
    final match = chartRegex.firstMatch(message.content);
    
    Widget contentWidget;
    
    final cleanedText = _cleanContent(message.content);
    
    final markdownStyle = MarkdownStyleSheet(
      p: textStyle,
      listBullet: textStyle,
      strong: textStyle.copyWith(fontWeight: FontWeight.bold),
    );

    if (match != null && !isUser) {
      final jsonStr = match.group(1);
      
      contentWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cleanedText.isNotEmpty) MarkdownBody(data: cleanedText, styleSheet: markdownStyle),
          if (cleanedText.isNotEmpty) const SizedBox(height: 16),
          _buildChart(jsonStr, theme),
        ],
      );
    } else {
      contentWidget = MarkdownBody(data: cleanedText, styleSheet: markdownStyle);
    }

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
        decoration: BoxDecoration(
          color: isUser ? theme.primaryColor : theme.cardTheme.color,
          borderRadius: BorderRadius.circular(24).copyWith(
            bottomRight: isUser ? const Radius.circular(4) : null,
            bottomLeft: !isUser ? const Radius.circular(4) : null,
          ),
          border: isUser ? null : Border.all(color: theme.dividerColor.withOpacity(0.1)),
          boxShadow: [
            if (!isUser) BoxShadow(color: theme.primaryColor.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
            if (isUser) BoxShadow(color: theme.primaryColor.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: contentWidget,
      ),
    );
  }

  Widget _buildChart(String? jsonStr, ThemeData theme) {
    if (jsonStr == null) return const SizedBox();
    try {
      var cleanStr = jsonStr.trim();
      if (cleanStr.startsWith('```json')) cleanStr = cleanStr.substring(7);
      if (cleanStr.startsWith('```')) cleanStr = cleanStr.substring(3);
      if (cleanStr.endsWith('```')) cleanStr = cleanStr.substring(0, cleanStr.length - 3);
      cleanStr = cleanStr.trim();

      final data = jsonDecode(cleanStr);
      final type = data['type'] ?? 'line';
      final title = data['title']?.toString();
      final rawData = data['data'];

      List<String> labels = [];
      List<double> values = [];

      if (rawData is List) {
        for (var i = 0; i < rawData.length; i++) {
          var item = rawData[i];
          if (item == null) {
            labels.add(i.toString());
            values.add(0.0);
            continue;
          }

          if (item is num) {
            labels.add('Ponto ${i + 1}');
            values.add(item.toDouble());
            continue;
          }

          if (item is Map) {
            String name = 'Item ${i + 1}';
            double val = 0.0;

            if (item.containsKey('name')) {
              name = item['name'].toString();
            } else {
              final nameKeys = ['date', 'data', 'label', 'name', 'categoria', 'mes', 'dia'];
              for (var k in item.keys) {
                if (nameKeys.contains(k.toString().toLowerCase())) {
                  name = item[k].toString();
                  break;
                }
              }
            }

            if (item.containsKey('val')) {
              val = double.tryParse(item['val'].toString()) ?? 0.0;
            } else {
              final valKeys = ['value', 'valor', 'val', 'preco', 'quantidade', 'percentual', 'vigor'];
              bool foundVal = false;
              for (var k in item.keys) {
                if (valKeys.contains(k.toString().toLowerCase())) {
                  val = double.tryParse(item[k].toString()) ?? 0.0;
                  foundVal = true;
                  break;
                }
              }
              if (!foundVal) {
                for (var k in item.keys) {
                  if (item[k] is num) {
                    val = (item[k] as num).toDouble();
                    break;
                  }
                }
              }
            }
            labels.add(name);
            values.add(val);
          }
        }
      } else {
        labels = (data['labels'] as List?)?.map((e) => e.toString()).toList() ?? [];
        values = (data['values'] as List?)?.map((e) => double.tryParse(e.toString()) ?? 0.0).toList() ?? [];
      }

      if (labels.isEmpty || values.isEmpty) return const SizedBox();

      return Container(
        height: 250,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            if (title != null) ...[
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 16),
            ],
            Expanded(
              child: type == 'bar'
                  ? BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                if (value.toInt() >= 0 && value.toInt() < labels.length) {
                                  return Text(labels[value.toInt()], style: const TextStyle(fontSize: 10));
                                }
                                return const SizedBox();
                              },
                            ),
                          ),
                        ),
                        barGroups: List.generate(
                          values.length,
                          (i) => BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: values[i],
                                color: theme.primaryColor,
                                width: 16,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                if (value.toInt() >= 0 && value.toInt() < labels.length) {
                                  return Text(labels[value.toInt()], style: const TextStyle(fontSize: 10));
                                }
                                return const SizedBox();
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: List.generate(values.length, (i) => FlSpot(i.toDouble(), values[i])),
                            isCurved: true,
                            color: theme.primaryColor,
                            barWidth: 3,
                            belowBarData: BarAreaData(show: true, color: theme.primaryColor.withOpacity(0.1)),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      );
    } catch (e) {
      return Text('Erro ao renderizar gráfico: $e', style: const TextStyle(color: Colors.red, fontSize: 10));
    }
  }
}

class _ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool enabled;

  const _ChatInput({required this.controller, required this.onSend, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.dividerColor.withOpacity(0.1))),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    IconButton(onPressed: () {}, icon: const Icon(LucideIcons.paperclip, size: 20)),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        enabled: enabled,
                        decoration: const InputDecoration(
                          hintText: 'Pergunte à IA...',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onSubmitted: (_) => onSend(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onSend,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.primaryColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: theme.primaryColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4)),
                  ],
                ),
                child: const Icon(LucideIcons.send, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
