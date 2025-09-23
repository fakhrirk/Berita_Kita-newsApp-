import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:news_app/controllers/news_controller.dart';
import 'package:news_app/screens/detail_screen.dart';
import 'package:intl/intl.dart';

class ApiScreen extends StatelessWidget {
  final NewsController controller = Get.put(NewsController());
  final TextEditingController searchController = TextEditingController();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Obx(
          () => controller.isSearching.value
              ? TextField(
                  controller: searchController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Cari berita...',
                    border: InputBorder.none,
                  ),
                  onChanged: controller.applySearch,
                  onSubmitted: (_) => controller.isSearching(false),
                )
              : const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'BERITA',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: 'KITA',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                controller.isSearching.value ? Icons.close : Icons.search,
                color: Colors.black,
              ),
              onPressed: () {
                if (controller.isSearching.value) {
                  searchController.clear();
                  controller.applySearch("");
                }
                controller.isSearching.toggle();
              },
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.red),
          );
        }

        return SingleChildScrollView(
          child: Column(
            children: [
              // 🔥 Featured News
              if (controller.featuredNews.isNotEmpty &&
                  !controller.isSearching.value)
                SizedBox(
                  height: 250,

                  child: PageView.builder(
                    itemCount: controller.featuredNews.length,
                    itemBuilder: (context, index) {
                      final item = controller.featuredNews[index];
                      final imageUrl =
                          item['image']?['small'] ??
                          item['image']?['large'] ??
                          "";

                      return GestureDetector(
                        onTap: () =>
                            Get.to(() => DetailScreen(newsDetail: item)),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            imageUrl.isNotEmpty
                                ? Image.network(imageUrl, fit: BoxFit.cover)
                                : Container(color: Colors.grey.shade300),
                            Container(
                              color: Colors.black.withOpacity(0.4),
                              alignment: Alignment.bottomLeft,
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                item['title'] ?? "(Tidak ada judul)",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

              // 🔥 Filter Categories
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.filters.length,
                  itemBuilder: (context, index) {
                    final filter = controller.filters[index];
                    final isSelected =
                        filter == controller.selectedFilter.value;
                    return GestureDetector(
                      onTap: () => controller.filterNews(filter),
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.red : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          filter,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // 🔥 News List
              if (controller.filteredNews.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text(
                    "Tidak ada berita ditemukan",
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.filteredNews.length,
                  itemBuilder: (context, index) {
                    final item = controller.filteredNews[index];
                    final imageUrl =
                        item['image']?['small'] ??
                        item['image']?['large'] ??
                        "";

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: imageUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  imageUrl,
                                  width: 80,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Icon(
                                Icons.image,
                                size: 40,
                                color: Colors.grey,
                              ),
                        title: Text(
                          item['title'] ?? "(Tidak ada judul)",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          item['isoDate'] != null
                              ? getTimeAgo(item['isoDate'])
                              : "Tanggal tidak tersedia",
                        ),
                        trailing: Obx(
                          () => IconButton(
                            icon: Icon(
                              controller.isBookmarked(item['title'])
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: controller.isBookmarked(item['title'])
                                  ? Colors.red
                                  : Colors.grey,
                            ),
                            onPressed: () =>
                                controller.toggleBookmark(item['title']),
                          ),
                        ),
                        onTap: () =>
                            Get.to(() => DetailScreen(newsDetail: item)),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      }),
    );
  }
}
