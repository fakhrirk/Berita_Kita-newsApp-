import 'package:get/get.dart';
import 'package:news_app/api/api.dart';
import 'dart:math' as math;

class NewsController extends GetxController {
  var isLoading = false.obs;
  var isSearching = false.obs;
  var searchQuery = ''.obs;

  var filters = [
    'Semua',
    'Nasional',
    'Internasional',
    'Ekonomi',
    'Olahraga',
    'Teknologi',
    'Hiburan',
    'Gaya-hidup',
  ].obs;

  var selectedFilter = 'Semua'.obs;
  var allNews = <Map<String, dynamic>>[].obs;
  var filteredNews = <Map<String, dynamic>>[].obs;
  var featuredNews = <Map<String, dynamic>>[].obs;
  var bookmarkedArticles = <String>{}.obs;

  get searchNews => null;

  @override
  void onInit() {
    fetchNews("");
    super.onInit();
  }

  Future<void> fetchNews(String type) async {
    isLoading(true);
    final data = await Api().getApi(type: type);
    allNews.assignAll(data);

    if (data.isNotEmpty) {
      featuredNews.clear();
      List<Map<String, dynamic>> shuffledData = List.from(data)..shuffle(math.Random());
      int featuredCount = math.min(5, shuffledData.length);
      featuredNews.addAll(shuffledData.take(featuredCount));
      filteredNews.assignAll(data.where((item) => !featuredNews.contains(item)));
    }
    isLoading(false);
  }

  void applySearch(String query) {
    searchQuery(query);
    if (query.isEmpty) {
      filteredNews.assignAll(allNews.where((item) => !featuredNews.contains(item)));
    } else {
      filteredNews.assignAll(allNews.where((item) {
        final title = item['title'].toString().toLowerCase();
        final snippet = item["contentSnippet"].toString().toLowerCase();
        return (title.contains(query.toLowerCase()) || snippet.contains(query.toLowerCase())) &&
            !featuredNews.contains(item);
      }).toList());
    }
  }

  void filterNews(String filter) {
    selectedFilter(filter);
    fetchNews(filter == "Semua" ? "" : filter.toLowerCase());
  }

  void toggleBookmark(String articleTitle) {
    if (bookmarkedArticles.contains(articleTitle)) {
      bookmarkedArticles.remove(articleTitle);
    } else {
      bookmarkedArticles.add(articleTitle);
    }
  }

  bool isBookmarked(String articleTitle) {
    return bookmarkedArticles.contains(articleTitle);
  }
}
