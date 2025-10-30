import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukk_jobsueeker/controllers/NavbarController.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();

  // --- PERUBAHAN: Menambahkan state untuk mengelola UI ---
  bool _isSearching = false; // Mengontrol tampilan (default vs hasil)
  List<Map<String, String>> _searchResults = []; // Menyimpan hasil pencarian
  String _searchQuery = ""; // Menyimpan query pencarian
  // --- AKHIR PERUBAHAN ---

  // Data dummy untuk kategori
  final List<String> popularCategories = const [
    "UI/UX Designer",
    "Frontend Developer",
    "Data Scientist",
    "Software Engineer",
    "Marketing",
    "Internship",
  ];

  // Data dummy untuk pencarian terakhir
  final List<String> recentSearches = const [
    "Software Engineer",
    "Google",
    "UI/UX Designer",
    "Remote",
  ];

  // --- DATA DUMMY BARU UNTUK HASIL PENCARIAN ---
  // Dibuat berdasarkan screenshot yang kamu kirim
  final List<Map<String, String>> searchResultsData = const [
    {
      "image": "assets/Amazon.jpg", // Pastikan kamu punya gambar ini
      "title": "Senior Engineer",
      "company": "Amazon",
      "location": "Jakarta",
      "time": "05.00 - 19.00",
      "salary": "7.000.000 - 10.000.000",
      "status": "Open",
    },
    {
      "image": "assets/Apple.jpg", // Pastikan kamu punya gambar ini
      "title": "IOS Developer",
      "company": "Apple",
      "location": "Singapore",
      "time": "05.00 - 19.00",
      "salary": "7.000.000 - 10.000.000",
      "status": "Closed",
    },
    {
      "image": "assets/Microsoft.jpg", // Pastikan kamu punya gambar ini
      "title": "Software Engineer",
      "company": "Microsoft",
      "location": "Jakarta",
      "time": "05.00 - 19.00",
      "salary": "7.000.000 - 10.000.000",
      "status": "Open",
    },
  ];

  @override
  void initState() {
    super.initState();
    Provider.of<NavController>(context, listen: false)
        .addListener(_onTabChange);
  }

  @override
  void dispose() {
    Provider.of<NavController>(context, listen: false)
        .removeListener(_onTabChange);
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onTabChange() {
    final navController = context.read<NavController>();
    if (navController.currentIndex == 1 && !_isSearching) {
      // Hanya auto-focus jika di halaman pencarian default
      _searchFocusNode.requestFocus();
    }
  }

  // --- FUNGSI BARU UNTUK MELAKUKAN PENCARIAN ---
  void _performSearch(String query) {
    if (query.isEmpty) return;

    // Tutup keyboard
    _searchFocusNode.unfocus();

    setState(() {
      _isSearching = true; // Ganti UI ke mode hasil
      _searchQuery = query; // Simpan query
      _searchResults =
          searchResultsData; // Isi hasil pencarian (pakai data dummy)
      _searchController.text = query; // Set teks di search bar
    });
    print("Performing search for: $query");
  }

  // --- FUNGSI BARU UNTUK KEMBALI DARI PENCARIAN ---
  void _clearSearch() {
    setState(() {
      _isSearching = false; // Ganti UI kembali ke default
      _searchQuery = "";
      _searchResults = [];
      _searchController.clear(); // Kosongkan search bar
      _searchFocusNode.requestFocus(); // Langsung fokus lagi
    });
    print("Clearing search results");
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- PERUBAHAN: Judul sekarang dinamis ---
            _buildPageTitle(),
            // --- AKHIR PERUBAHAN ---
            _buildSearchBar(),
            const SizedBox(height: 24),

            // --- PERUBAHAN: Tampilan dinamis berdasarkan state ---
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _isSearching
                  ? _buildSearchResults() // Tampilan hasil pencarian
                  : _buildDefaultSearch(), // Tampilan default
            ),
            // --- AKHIR PERUBAHAN ---
          ],
        ),
      ),
    );
  }

  // --- WIDGET-WIDGET PEMBANTU ---

  // --- PERUBAHAN: Judul dinamis & ada tombol 'Back' ---
  Widget _buildPageTitle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Row(
        children: [
          // Tampilkan tombol back hanya jika sedang dalam mode hasil pencarian
          if (_isSearching)
            InkWell(
              onTap: _clearSearch,
              borderRadius: BorderRadius.circular(12),
              child: const Padding(
                padding: EdgeInsets.only(right: 12.0),
                child: Icon(
                  Icons.arrow_back_ios,
                  color: Color(0xFF1A1A1A),
                  size: 20,
                ),
              ),
            ),
          Text(
            _isSearching ? "Search Results" : "Find Your Dream Job",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }
  // --- AKHIR PERUBAHAN ---

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.05),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: TextField(
          focusNode: _searchFocusNode,
          controller: _searchController,
          // --- PERUBAHAN: Menambahkan onSubmitted ---
          onSubmitted: (query) {
            _performSearch(query);
          },
          // --- AKHIR PERUBAHAN ---
          decoration: InputDecoration(
            hintText: "Search for jobs or companies...",
            hintStyle: const TextStyle(color: Color(0xFF9E9E9E)),
            prefixIcon: const Icon(Icons.search, color: Color(0xFF5A5A5A)),
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: InkWell(
                onTap: () {
                  print("Filter button tapped!");
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0059FF).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.filter_list,
                    color: Color(0xFF0059FF),
                  ),
                ),
              ),
            ),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
      ),
    );
  }

  // --- WIDGET BARU: Tampilan default (kategori & riwayat) ---
  Widget _buildDefaultSearch() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Popular Categories"),
        const SizedBox(height: 16),
        _buildCategoryChips(),
        const SizedBox(height: 24),
        _buildSectionTitle(
          "Recent Searches",
          actionWidget: InkWell(
            onTap: () {
              print("Clear all recent searches tapped!");
            },
            child: const Text(
              "Clear all",
              style: TextStyle(
                color: Color(0xFFE74C3C), // Warna Error
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildRecentSearchList(),
      ],
    );
  }
  // --- AKHIR WIDGET BARU ---

  // --- WIDGET BARU: Tampilan hasil pencarian ---
  Widget _buildSearchResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Judul hasil
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                color: Color(0xFF5A5A5A),
                fontSize: 16,
              ),
              children: [
                const TextSpan(text: "Showing results for "),
                TextSpan(
                  text: "'$_searchQuery'",
                  style: const TextStyle(
                    color: Color(0xFF0059FF),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Daftar hasil
        ListView.builder(
          itemCount: _searchResults.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemBuilder: (context, index) {
            final job = _searchResults[index];
            return _buildJobResultCard(job);
          },
        ),
      ],
    );
  }
  // --- AKHIR WIDGET BARU ---

  // --- WIDGET CARD BARU: Desain dari screenshot ---
  Widget _buildJobResultCard(Map<String, String> job) {
    bool isOpen = job["status"] == "Open";
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              job["image"]!,
              width: 60, // Disesuaikan agar pas
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job["title"]!,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                Text(
                  job["company"]!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: Color(0xFF5A5A5A),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 14, color: Color(0xFF9E9E9E)),
                    const SizedBox(width: 4),
                    Text(
                      job["location"]!,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF5A5A5A)),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.access_time_outlined,
                        size: 14, color: Color(0xFF9E9E9E)),
                    const SizedBox(width: 4),
                    Text(
                      job["time"]!,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF5A5A5A)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.attach_money_outlined,
                        size: 14, color: Color(0xFF9E9E9E)),
                    const SizedBox(width: 4),
                    Text(
                      job["salary"]!,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF5A5A5A)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isOpen
                        ? const Color(0xFF2ECC71) // Warna Sukses
                        : const Color(0xFFE74C3C), // Warna Error
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isOpen ? "Open For Apply" : "Closed For Apply",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // --- AKHIR WIDGET CARD BARU ---

  Widget _buildSectionTitle(String title, {Widget? actionWidget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF1A1A1A),
            ),
          ),
          if (actionWidget != null) actionWidget,
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Wrap(
        spacing: 12.0,
        runSpacing: 12.0,
        children: popularCategories.map((category) {
          return InkWell(
            onTap: () {
              // --- PERUBAHAN: Memanggil fungsi pencarian ---
              _performSearch(category);
              // --- AKHIR PERUBAHAN ---
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E5E5)),
              ),
              child: Text(
                category,
                style: const TextStyle(
                  color: Color(0xFF5A5A5A),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRecentSearchList() {
    return ListView.builder(
      itemCount: recentSearches.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (context, index) {
        final search = recentSearches[index];
        return ListTile(
          onTap: () {
            // --- PERUBAHAN: Memanggil fungsi pencarian ---
            _performSearch(search);
            // --- AKHIR PERUBAHAN ---
          },
          leading: const Icon(Icons.history, color: Color(0xFF9E9E9E)),
          title: Text(
            search,
            style: const TextStyle(
              color: Color(0xFF5A5A5A),
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: const Icon(Icons.north_west,
              color: Color(0xFF9E9E9E), size: 16),
        );
      },
    );
  }
}

