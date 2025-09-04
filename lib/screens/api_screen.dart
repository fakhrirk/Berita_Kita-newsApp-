import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:news_app/api/api.dart';
import 'package:news_app/screens/detail_screen.dart';
import 'dart:math' as math; // Fixed import to use math prefix

class ApiScreen extends StatefulWidget {
  const ApiScreen({super.key});

  @override
  State<ApiScreen> createState() => _ApiScreenState();
}

class _ApiScreenState extends State<ApiScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _filters = [
    'Semua',
    'Nasional',
    'Internasional',
    'Ekonomi',
    'Olahraga',
    'Teknologi',
    'Hiburan',
    'Gaya-hidup',
  ];
  String _selectedFilter = 'Semua';
  List<Map<String, dynamic>> _allNews = [];
  List<Map<String, dynamic>> _filterUpdate = [];
  List<Map<String, dynamic>> _featuredNews = [];
  bool isLoading = false;
  bool _isSearching = false;
  Set<String> _bookmarkedArticles = <String>{};

  String getEndpoint(String type) {
    if (type == "Semua" || type.isEmpty) {
      return "https://berita-indo-api.vercel.app/v1/cnn-news/";
    } else {
      Map<String, String> categoryMap = {
        'Nasional': 'nasional',
        'Internasional': 'internasional',
        'Ekonomi': 'ekonomi',
        'Olahraga': 'olahraga',
        'Teknologi': 'teknologi',
        'Hiburan': 'hiburan',
        'Gaya-hidup': 'gayahidup',
      };
      return "https://berita-indo-api.vercel.app/v1/cnn-news/${categoryMap[type] ?? type.toLowerCase()}";
    }
  }

  String getActualCategory(Map<String, dynamic> newsItem) {
    if (newsItem.containsKey('category') && newsItem['category'] != null) {
      String apiCategory = newsItem['category'].toString().toLowerCase();
      // Map API categories to our display categories
      Map<String, String> categoryMapping = {
        'nasional': 'Nasional',
        'internasional': 'Internasional',
        'ekonomi': 'Ekonomi',
        'olahraga': 'Olahraga',
        'teknologi': 'Teknologi',
        'hiburan': 'Hiburan',
        'gayahidup': 'Gaya-hidup',
        'gaya-hidup': 'Gaya-hidup',
      };
      if (categoryMapping.containsKey(apiCategory)) {
        return categoryMapping[apiCategory]!;
      }
    }

    final title = newsItem['title'].toString().toLowerCase();
    final content = newsItem['contentSnippet'].toString().toLowerCase();
    final fullText = '$title $content';

    // Teknologi keywords - more comprehensive
    if (fullText.contains(
      RegExp(
        r'\b(teknologi|digital|internet|smartphone|aplikasi|software|ai|artificial intelligence|gadget|komputer|laptop|android|ios|startup|fintech|e-commerce|online|website|cyber|data|cloud|bitcoin|cryptocurrency)\b',
      ),
    )) {
      return 'Teknologi';
    }
    // Olahraga keywords
    else if (fullText.contains(
      RegExp(
        r'\b(sepak bola|bola|liga|piala|timnas|olahraga|atlet|pertandingan|turnamen|olimpiade|asian games|sea games|badminton|tenis|basket|voli|renang|atletik|manchester|barcelona|real madrid|chelsea|arsenal|liverpool)\b',
      ),
    )) {
      return 'Olahraga';
    }
    // Ekonomi keywords
    else if (fullText.contains(
      RegExp(
        r'\b(ekonomi|bisnis|saham|bank|rupiah|investasi|keuangan|pajak|inflasi|ekspor|impor|perdagangan|industri|perusahaan|korporat|finansial|modal|kredit|pinjaman|asuransi)\b',
      ),
    )) {
      return 'Ekonomi';
    }
    // Hiburan keywords
    else if (fullText.contains(
      RegExp(
        r'\b(hiburan|film|musik|artis|selebriti|konser|drama|entertainment|celebrity|hollywood|bollywood|k-pop|penyanyi|aktor|aktris|sinetron|variety show|reality show)\b',
      ),
    )) {
      return 'Hiburan';
    }
    // Gaya hidup keywords
    else if (fullText.contains(
      RegExp(
        r'\b(gaya hidup|lifestyle|fashion|kuliner|makanan|resep|kesehatan|diet|traveling|wisata|hotel|restoran|cafe|beauty|skincare|makeup|wedding|pernikahan)\b',
      ),
    )) {
      return 'Gaya-hidup';
    }
    // Internasional keywords
    else if (fullText.contains(
      RegExp(
        r'\b(internasional|dunia|luar negeri|amerika|china|eropa|jepang|korea|singapura|malaysia|thailand|vietnam|australia|india|rusia|ukraina|palestina|israel|pbb|nato|asean|g20|trump|biden|putin)\b',
      ),
    )) {
      return 'Internasional';
    }
    // Nasional keywords (default for Indonesian content)
    else if (fullText.contains(
      RegExp(
        r'\b(nasional|indonesia|jakarta|surabaya|bandung|medan|semarang|yogyakarta|bali|presiden|menteri|dpr|mpr|kpk|polri|tni|jokowi|prabowo|megawati|sby|gubernur|walikota|bupati|camat|lurah)\b',
      ),
    )) {
      return 'Nasional';
    }

    // More intelligent fallback based on source patterns
    // If no specific category detected, analyze source patterns
    if (title.contains('ri ') ||
        title.contains('indonesia') ||
        content.contains('indonesia')) {
      return 'Nasional';
    }

    // Default fallback - return Nasional as most Indonesian news is national
    return 'Nasional';
  }

  Future<void> fetchNews(String type) async {
    setState(() {
      isLoading = true;
    });

    final data = await Api().getApi(type: type);
    setState(() {
      _allNews = data;
      _filterUpdate = data;
      if (data.isNotEmpty) {
        _featuredNews = [];
        List<Map<String, dynamic>> shuffledData = List.from(data)
          ..shuffle(math.Random());
        int featuredCount = math.min(5, shuffledData.length);
        for (int i = 0; i < featuredCount; i++) {
          _featuredNews.add(shuffledData[i]);
        }
        // Remove featured news from regular list
        _filterUpdate = data
            .where((item) => !_featuredNews.contains(item))
            .toList();
      }
      isLoading = false;
    });
  }

  _applySearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _filterUpdate = _allNews
            .where((item) => !_featuredNews.contains(item))
            .toList();
      });
    } else {
      setState(() {
        _filterUpdate = _allNews.where((item) {
          final title = item['title'].toString().toLowerCase();
          final snippet = item["contentSnippet"].toString().toLowerCase();
          final search = query.toLowerCase();
          return (title.contains(search) || snippet.contains(search)) &&
              !_featuredNews.contains(item);
        }).toList();
      });
    }
  }

  void initState() {
    super.initState();
    fetchNews("");

    _searchController.addListener(() {
      _applySearch(_searchController.text);
    });
  }

  void _filterNews(String filter) {
    setState(() {
      _selectedFilter = filter;
      fetchNews(filter == "Semua" ? "" : filter.toLowerCase());
    });
  }

  String formatDate(String date) {
    DateTime dateTime = DateTime.parse(date);
    return DateFormat('dd MMM yyyy').format(dateTime);
  }

  String getTimeAgo(String date) {
    DateTime dateTime = DateTime.parse(date);
    Duration difference = DateTime.now().difference(dateTime);

    if (difference.inHours < 1) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hour ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }

  void _toggleBookmark(String articleTitle) {
    setState(() {
      if (_bookmarkedArticles.contains(articleTitle)) {
        _bookmarkedArticles.remove(articleTitle);
      } else {
        _bookmarkedArticles.add(articleTitle);
      }
    });
  }

  bool _isBookmarked(String articleTitle) {
    return _bookmarkedArticles.contains(articleTitle);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Cari berita...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                style: const TextStyle(color: Colors.black, fontSize: 18),
                onSubmitted: (query) {
                  setState(() {
                    _isSearching = false;
                  });
                },
              )
            : Row(
                children: [
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'BERITA',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        TextSpan(
                          text: 'KITA',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: Colors.black,
              size: 24,
            ),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _searchController.clear();
                  _filterUpdate = _allNews
                      .where((item) => !_featuredNews.contains(item))
                      .toList();
                }
                _isSearching = !_isSearching;
              });
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.red),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        if (_featuredNews.isNotEmpty && !_isSearching)
                          Container(
                            margin: const EdgeInsets.all(16),
                            height: 280,
                            child: PageView.builder(
                              itemCount: _featuredNews.length,
                              itemBuilder: (context, index) {
                                final featuredItem = _featuredNews[index];
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => DetailScreen(
                                          newsDetail: featuredItem,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          spreadRadius: 1,
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Stack(
                                        children: [
                                          Container(
                                            width: double.infinity,
                                            height: double.infinity,
                                            child: Image.network(
                                              featuredItem['image']['large'],
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                    return Container(
                                                      color:
                                                          Colors.grey.shade300,
                                                      child: const Icon(
                                                        Icons.broken_image,
                                                        color: Colors.grey,
                                                        size: 50,
                                                      ),
                                                    );
                                                  },
                                            ),
                                          ),
                                          Container(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.transparent,
                                                  Colors.black.withOpacity(0.7),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 16,
                                            right: 16,
                                            child: GestureDetector(
                                              onTap: () => _toggleBookmark(
                                                featuredItem['title'],
                                              ),
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  8,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withOpacity(0.9),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Icon(
                                                  _isBookmarked(
                                                        featuredItem['title'],
                                                      )
                                                      ? Icons.bookmark
                                                      : Icons.bookmark_border,
                                                  color:
                                                      _isBookmarked(
                                                        featuredItem['title'],
                                                      )
                                                      ? Colors.red
                                                      : Colors.black,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            bottom: 16,
                                            left: 16,
                                            right: 16,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.blue,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    _selectedFilter == 'Semua'
                                                        ? getActualCategory(
                                                            featuredItem,
                                                          )
                                                        : _selectedFilter,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  featuredItem['title'],
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                    height: 1.3,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 6,
                                                            vertical: 2,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.red,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              3,
                                                            ),
                                                      ),
                                                      child: const Text(
                                                        'CNN',
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      getTimeAgo(
                                                        featuredItem['isoDate'],
                                                      ),
                                                      style: const TextStyle(
                                                        color: Colors.white70,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                        Container(
                          height: 60,
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: _filters.map((filter) {
                                final isSelected = _selectedFilter == filter;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 32.0),
                                  child: GestureDetector(
                                    onTap: () => _filterNews(filter),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          filter,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color: isSelected
                                                ? Colors.black
                                                : Colors.grey.shade600,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          height: 3,
                                          width: filter.length * 8.0,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? Colors.red
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),

                        _filterUpdate.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Text(
                                  "Tidak ada berita ditemukan", // Indonesian text
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                itemCount: _filterUpdate.length,
                                itemBuilder: (context, index) {
                                  final item = _filterUpdate[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                DetailScreen(newsDetail: item),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.grey.withOpacity(
                                                0.1,
                                              ),
                                              spreadRadius: 1,
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  const BorderRadius.horizontal(
                                                    left: Radius.circular(12),
                                                  ),
                                              child: Container(
                                                width: 80,
                                                height: 80,
                                                child: Image.network(
                                                  item['image']['small'] ??
                                                      item['image']['large'],
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) {
                                                        return Container(
                                                          color: Colors
                                                              .grey
                                                              .shade200,
                                                          child: const Icon(
                                                            Icons.broken_image,
                                                            color: Colors.grey,
                                                            size: 30,
                                                          ),
                                                        );
                                                      },
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  12,
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 6,
                                                                vertical: 2,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: Colors
                                                                .blue
                                                                .shade100,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  3,
                                                                ),
                                                          ),
                                                          child: Text(
                                                            _selectedFilter ==
                                                                    'Semua'
                                                                ? getActualCategory(
                                                                    item,
                                                                  )
                                                                : _selectedFilter,
                                                            style: TextStyle(
                                                              fontSize: 10,
                                                              color: Colors
                                                                  .blue
                                                                  .shade700,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ),
                                                        const Spacer(),
                                                        Text(
                                                          getTimeAgo(
                                                            item['isoDate'],
                                                          ),
                                                          style: TextStyle(
                                                            fontSize: 10,
                                                            color: Colors
                                                                .grey
                                                                .shade600,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 6),
                                                    Text(
                                                      item['title'],
                                                      style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.black,
                                                        height: 1.3,
                                                      ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                right: 12,
                                              ),
                                              child: GestureDetector(
                                                onTap: () => _toggleBookmark(
                                                  item['title'],
                                                ),
                                                child: Icon(
                                                  _isBookmarked(item['title'])
                                                      ? Icons.bookmark
                                                      : Icons.bookmark_border,
                                                  color:
                                                      _isBookmarked(
                                                        item['title'],
                                                      )
                                                      ? Colors.red
                                                      : Colors.grey.shade400,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
