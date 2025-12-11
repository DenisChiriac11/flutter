import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/stations_provider.dart';

class StationsPage extends ConsumerStatefulWidget {
  final bool isDarkTheme;

  const StationsPage({
    super.key,
    this.isDarkTheme = true,
  });

  static const String routePath = '/stations';

  @override
  ConsumerState<StationsPage> createState() => _StationsPageState();
}

class _StationsPageState extends ConsumerState<StationsPage> {
  final _searchController = TextEditingController();
  String? _selectedCounty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final backgroundColor = isDark ? Colors.black : Colors.grey[50];
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];
    
    final counties = ref.watch(countiesProvider);
    final filteredStations = ref.watch(filteredStationsProvider);
    
    // Filter by county if selected
    final displayStations = _selectedCounty == null
        ? filteredStations
        : filteredStations
            .where((station) => station.county == _selectedCounty)
            .toList();

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          'Police Stations',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF007AFF), // Apple blue
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Search field
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search stations...',
                hintStyle: TextStyle(color: subtitleColor),
                prefixIcon: Icon(Icons.search, color: subtitleColor),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: subtitleColor),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(searchStationsProvider.notifier).state = '';
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: isDark ? Colors.grey[800]! : Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: isDark ? Colors.grey[800]! : Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF007AFF), width: 2),
                ),
                filled: true,
                fillColor: cardColor,
              ),
              style: TextStyle(color: textColor),
              onChanged: (value) {
                ref.read(searchStationsProvider.notifier).state = value;
              },
            ),
          ),
          
          // County filter
          if (counties.isNotEmpty)
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: counties.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: const Text('All'),
                        labelStyle: TextStyle(
                          color: _selectedCounty == null 
                              ? Colors.white 
                              : (isDark ? Colors.white : Colors.black87),
                        ),
                        backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                        selectedColor: const Color(0xFF007AFF),
                        checkmarkColor: Colors.white,
                        selected: _selectedCounty == null,
                        onSelected: (selected) {
                          setState(() => _selectedCounty = null);
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: _selectedCounty == null 
                                ? Colors.transparent 
                                : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
                          ),
                        ),
                      ),
                    );
                  }
                  
                  final county = counties[index - 1];
                  final isSelected = _selectedCounty == county;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(county),
                      labelStyle: TextStyle(
                        color: isSelected 
                            ? Colors.white 
                            : (isDark ? Colors.white : Colors.black87),
                      ),
                      backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                      selectedColor: const Color(0xFF007AFF),
                      checkmarkColor: Colors.white,
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() => _selectedCounty = selected ? county : null);
                      },
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected 
                                ? Colors.transparent 
                                : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
                          ),
                        ),
                    ),
                  );
                },
              ),
            ),
          
          const SizedBox(height: 8),
          
          // Stations list
          Expanded(
            child: displayStations.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_off,
                          size: 64,
                          color: subtitleColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No stations found',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18, 
                            fontWeight: FontWeight.w500
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: displayStations.length,
                    itemBuilder: (context, index) {
                      final station = displayStations[index];
                      return Card(
                        color: cardColor,
                        elevation: isDark ? 0 : 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: isDark ? BorderSide(color: Colors.grey[800]!) : BorderSide.none,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF007AFF).withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.location_on, color: Color(0xFF007AFF)),
                          ),
                          title: Text(
                            station.name,
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            station.county,
                            style: TextStyle(color: subtitleColor),
                          ),
                          trailing: Icon(
                            Icons.chevron_right,
                            color: subtitleColor,
                          ),
                          onTap: () {
                            _openGoogleMaps(station);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _openGoogleMaps(dynamic station) async {
    final String googleMapsUrl =
        'https://www.google.com/maps/search/?api=1&query=${station.latitude},${station.longitude}';
    
    if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
      await launchUrl(Uri.parse(googleMapsUrl), mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open Google Maps'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
