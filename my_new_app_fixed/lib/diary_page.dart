import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_new_app_fixed/diary_service.dart';
import 'package:provider/provider.dart';

class DiaryPage extends StatefulWidget {
  static const String id = 'DiaryPage';
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  final PageController _pageController = PageController();
  String? _editingDocId;
  int _currentPage = 0;

  static const Color primaryColor = Color(0xFF1B998B);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index, List<DiaryEntry> entries) {
    setState(() {
      _currentPage = index;
    });
    if (_editingDocId != null &&
        index < entries.length &&
        entries[index].id != _editingDocId) {
      setState(() {
        _editingDocId = null;
      });
    }
  }

  Future<void> _addNewEntry(DiaryService diaryService) async {
    final newDoc = await diaryService.addEntry('');
    setState(() {
      _editingDocId = newDoc.id;
    });
  }

  Future<void> _saveEntry(
    DiaryService diaryService,
    String docId,
    String content,
  ) async {
    if (content.trim().isEmpty) {
      await diaryService.deleteEntry(docId);
    } else {
      await diaryService.updateEntry(docId, content.trim());
    }
    setState(() {
      _editingDocId = null;
    });
  }

  void _editEntry(String docId) {
    setState(() {
      _editingDocId = docId;
    });
  }

  void _cancelEdit(DiaryService diaryService, DiaryEntry entry) {
    if (entry.content.isEmpty) {
      diaryService.deleteEntry(entry.id);
    }
    setState(() {
      _editingDocId = null;
    });
  }

  Future<void> _deleteEntry(DiaryService diaryService, String docId) async {
    await diaryService.deleteEntry(docId);
  }

  @override
  Widget build(BuildContext context) {
    final diaryService = Provider.of<DiaryService>(context);

    return Scaffold(
      backgroundColor: primaryColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.black,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          'Diary',
          style: TextStyle(
            color: Color(0xFFF4D35E),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: diaryService.getEntries(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Something went wrong.',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final entries = snapshot.data!.docs
              .map((doc) => DiaryEntry.fromSnapshot(doc))
              .toList();

          if (entries.isEmpty) {
            return _buildEmptyState(diaryService);
          }

          return Column(
            children: [
              Expanded(
                child: _buildDiaryPages(entries, diaryService),
              ),
              _buildEntriesPreview(entries),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addNewEntry(diaryService),
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildEmptyState(DiaryService diaryService) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'No entries yet.',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _addNewEntry(diaryService),
            child: const Text('Add your first entry'),
          ),
        ],
      ),
    );
  }

  Widget _buildDiaryPages(List<DiaryEntry> entries, DiaryService diaryService) {
    if (_editingDocId != null) {
      final newIndex = entries.indexWhere((e) => e.id == _editingDocId);
      if (newIndex != -1) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_pageController.hasClients && _pageController.page != newIndex) {
            _pageController.jumpToPage(newIndex);
          }
        });
      }
    }
    return PageView.builder(
      controller: _pageController,
      onPageChanged: (index) => _onPageChanged(index, entries),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return _buildPage(entry, diaryService);
      },
    );
  }

  Widget _buildPage(DiaryEntry entry, DiaryService diaryService) {
    final isEditing = entry.id == _editingDocId;
    final formattedDate = DateFormat.yMMMMd().format(entry.date);

    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(26),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                formattedDate,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            ),
            const Divider(),
            Expanded(
              child: isEditing
                  ? _buildEditableLinedPaper(entry, diaryService)
                  : _buildReadOnlyLinedPaper(entry, diaryService),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableLinedPaper(
    DiaryEntry entry,
    DiaryService diaryService,
  ) {
    final controller = TextEditingController(text: entry.content);

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: LinedPaperPainter(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TextField(
                  controller: controller,
                  autofocus: true,
                  maxLines: null,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Start writing...',
                  ),
                  style: const TextStyle(fontSize: 16, height: 2.0),
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => _cancelEdit(diaryService, entry),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () =>
                  _saveEntry(diaryService, entry.id, controller.text),
              child: const Text('Save'),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildReadOnlyLinedPaper(
    DiaryEntry entry,
    DiaryService diaryService,
  ) {
    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _editEntry(entry.id),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: LinedPaperPainter(),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                  child: Text(
                    entry.content.isEmpty ? 'Tap to edit...' : entry.content,
                    style: TextStyle(
                      fontSize: 16,
                      height: 2.0,
                      color: entry.content.isEmpty ? Colors.grey : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _editEntry(entry.id),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final confirm = await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Entry?'),
                    content: const Text('Are you sure you want to delete this diary entry?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  _deleteEntry(diaryService, entry.id);
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEntriesPreview(List<DiaryEntry> entries) {
    return Container(
      height: 120,
      color: primaryColor.withAlpha(128),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          final isSelected = index == _currentPage;

          return GestureDetector(
            onTap: () {
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            child: Container(
              width: 150,
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: isSelected
                    ? Border.all(color: const Color(0xFFF4D35E), width: 3)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(26),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.yMd().format(entry.date),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      entry.content,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 3,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class LinedPaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1.0;

    const double lineHeight = 32.0;
    for (double i = lineHeight; i < size.height; i += lineHeight) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DiaryEntry {
  final String id;
  final String content;
  final DateTime date;

  DiaryEntry({
    required this.id,
    required this.content,
    required this.date,
  });

  factory DiaryEntry.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data();

    if (data == null || data is! Map<String, dynamic>) {
      return DiaryEntry(
        id: doc.id,
        content: 'Invalid data format',
        date: DateTime.now(),
      );
    }

    DateTime parsedDate;
    final dateData = data['date'];
    if (dateData is Timestamp) {
      parsedDate = dateData.toDate();
    } else {
      parsedDate = DateTime.now();
    }

    return DiaryEntry(
      id: doc.id,
      content: data['content'] as String? ?? '',
      date: parsedDate,
    );
  }
}
