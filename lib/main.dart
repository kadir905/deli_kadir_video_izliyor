import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const DeliKadirApp());

class DeliKadirApp extends StatelessWidget {
  const DeliKadirApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Deli Kadir Video İzliyor',
        theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: const Color(0xFF0B0D12), colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF5B35), brightness: Brightness.dark), useMaterial3: true),
        home: const HomeScreen(),
      );
}

class VideoItem {
  final String title, category, image, duration, views, description;
  final String? localPath;
  final AssetEntity? asset;
  final DateTime? date;
  const VideoItem({required this.title, required this.category, required this.image, required this.duration, required this.views, required this.description, this.localPath, this.asset, this.date});
}

class AppNotification {
  final String title, message;
  final DateTime date;
  bool isRead;
  AppNotification({required this.title, required this.message, required this.date, this.isRead = false});
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  String category = 'Tümü', query = '';
  bool newestFirst = true;
  bool scanning = true;
  String? scanMessage;
  final localVideos = <VideoItem>[];
  final favorites = <String>{};
  final notifications = <AppNotification>[];
  int get unreadNotifications => notifications.where((item) => !item.isRead).length;
  List<VideoItem> get filtered {
    final result = localVideos.where((v) => (category == 'Tümü' || v.category == category) && v.title.toLowerCase().contains(query.toLowerCase())).toList();
    result.sort((a, b) {
      final aDate = a.date ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.date ?? DateTime.fromMillisecondsSinceEpoch(0);
      return newestFirst ? bDate.compareTo(aDate) : aDate.compareTo(bDate);
    });
    return result;
  }

  @override
  void initState() {
    super.initState();
    _scanDeviceVideos();
  }

  Future<void> _scanDeviceVideos() async {
    try {
      final permission = await PhotoManager.requestPermissionExtend();
      if (!permission.isAuth && !permission.hasAccess) {
        if (mounted) setState(() { scanning = false; scanMessage = 'Videoları listelemek için medya izni gerekli.'; });
        return;
      }
      final paths = await PhotoManager.getAssetPathList(type: RequestType.video, hasAll: true, onlyAll: true);
      final found = <VideoItem>[];
      for (final path in paths) {
        final assets = await path.getAssetListPaged(page: 0, size: 500);
        for (final asset in assets) {
          final file = await asset.file;
          if (file == null) continue;
          found.add(VideoItem(title: asset.title ?? 'Cihaz videosu', category: 'Cihaz', image: '', duration: _formatDuration(asset.duration), views: 'Cihaz', description: 'Cihazındaki video', localPath: file.path, asset: asset, date: asset.createDateTime));
        }
      }
      if (mounted) setState(() {
        localVideos..clear()..addAll(found);
        scanning = false;
        if (found.isNotEmpty) {
          notifications.insert(0, AppNotification(title: 'Videolar hazır', message: '${found.length} video telefonundan yüklendi.', date: DateTime.now()));
        }
      });
    } catch (_) {
      if (mounted) setState(() { scanning = false; scanMessage = 'Videolar taranırken bir sorun oluştu.'; });
    }
  }

  String _formatDuration(int seconds) => '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: IndexedStack(index: tab, children: [_discover(), _simplePage(Icons.download_done_rounded, 'İndirilenler', 'İnternetsiz izlemek için kaydettiğin videolar burada.'), _favoritesPage(), _profilePage()])),
        bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (i) => setState(() => tab = i), backgroundColor: const Color(0xFF11141B), indicatorColor: const Color(0x33FF5B35), destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Keşfet'), NavigationDestination(icon: Icon(Icons.download_outlined), selectedIcon: Icon(Icons.download), label: 'İndirilen'), NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favoriler'), NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ]),
      );

  Widget _discover() => CustomScrollView(slivers: [
        SliverPadding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 0), sliver: SliverToBoxAdapter(child: Row(children: [Expanded(child: Image.asset('assets/deli_kadir_logo.png', height: 82, alignment: Alignment.centerLeft, fit: BoxFit.contain)), Stack(children: [IconButton(onPressed: _openNotifications, icon: const Icon(Icons.notifications_none_rounded)), if (unreadNotifications > 0) Positioned(right: 4, top: 2, child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Color(0xFFFF5B35), shape: BoxShape.circle), child: Text('$unreadNotifications', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))))])]))),
        SliverPadding(padding: const EdgeInsets.fromLTRB(20, 24, 20, 0), sliver: SliverToBoxAdapter(child: TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(hintText: 'Video, kanal veya konu ara...', prefixIcon: Icon(Icons.search), filled: true, fillColor: Color(0xFF171B23), border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide.none))))),
        if (localVideos.isNotEmpty) SliverPadding(padding: const EdgeInsets.fromLTRB(20, 22, 20, 0), sliver: SliverToBoxAdapter(child: _hero(localVideos.first))),
        if (scanning) const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.only(top: 18), child: Center(child: CircularProgressIndicator(color: Color(0xFFFF5B35))))),
        if (scanMessage != null) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), child: Text(scanMessage!, style: const TextStyle(color: Colors.white60)))),
        if (localVideos.isNotEmpty) SliverPadding(padding: const EdgeInsets.fromLTRB(20, 26, 20, 14), sliver: SliverToBoxAdapter(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Videolarım', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), DropdownButton<bool>(value: newestFirst, underline: const SizedBox.shrink(), dropdownColor: const Color(0xFF171B23), items: const [DropdownMenuItem(value: true, child: Text('En yeni')), DropdownMenuItem(value: false, child: Text('En eski'))], onChanged: (value) { if (value != null) setState(() => newestFirst = value); })]))),
        if (localVideos.isNotEmpty) SliverToBoxAdapter(child: SizedBox(height: 42, child: ListView(padding: const EdgeInsets.symmetric(horizontal: 20), scrollDirection: Axis.horizontal, children: ['Tümü', 'Cihaz'].map(_chip).toList()))),
        const SliverPadding(padding: EdgeInsets.fromLTRB(20, 26, 20, 12), sliver: SliverToBoxAdapter(child: Text('Telefonundaki videolar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)))),
        if (filtered.isEmpty) const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(30), child: Center(child: Text('Aramana uygun video bulunamadı.')))) else SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverGrid(delegate: SliverChildBuilderDelegate((_, i) => _card(filtered[i]), childCount: filtered.length), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 14, mainAxisSpacing: 20, childAspectRatio: .72))),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ]);

  Widget _image(Object value) {
    if (value is VideoItem && value.asset != null) {
      return FutureBuilder(future: value.asset!.thumbnailDataWithSize(const ThumbnailSize(600, 400)), builder: (_, snapshot) => snapshot.data != null ? Image.memory(snapshot.data!, fit: BoxFit.cover) : _imageFallback());
    }
    final url = value is VideoItem ? value.image : value as String;
    if (url.isEmpty) return _imageFallback();
    return Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _imageFallback());
  }

  Widget _imageFallback() => Container(color: const Color(0xFF242A35), child: const Center(child: Icon(Icons.movie_outlined, size: 42, color: Colors.white38)));
  Widget _hero(VideoItem v) => GestureDetector(onTap: () => _open(v), child: ClipRRect(borderRadius: BorderRadius.circular(24), child: Stack(children: [SizedBox(height: 245, width: double.infinity, child: _image(v.image)), Container(height: 245, decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xE6000000)]))), Positioned(left: 18, top: 18, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFFF5B35), borderRadius: BorderRadius.circular(8)), child: const Text('YENİ BÖLÜM', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)))), const Positioned(right: 16, top: 16, child: CircleAvatar(backgroundColor: Color(0x99000000), child: Icon(Icons.play_arrow_rounded, size: 28))), Positioned(left: 18, bottom: 18, right: 18, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(v.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)), const SizedBox(height: 5), Text('${v.views} izlenme  •  ${v.duration}', style: const TextStyle(color: Colors.white70, fontSize: 12))]))])));
  Widget _chip(String value) { final selected = value == category; return Padding(padding: const EdgeInsets.only(right: 10), child: ChoiceChip(label: Text(value), selected: selected, onSelected: (_) => setState(() => category = value), selectedColor: const Color(0xFFFF5B35), backgroundColor: const Color(0xFF171B23), labelStyle: TextStyle(color: selected ? Colors.white : Colors.white70, fontWeight: FontWeight.bold))); }
  Widget _card(VideoItem v) => GestureDetector(onTap: () => _open(v), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Stack(children: [ClipRRect(borderRadius: BorderRadius.circular(16), child: SizedBox(width: double.infinity, child: _image(v))), Positioned(bottom: 8, right: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(5)), child: Text(v.duration, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)))), Positioned(top: 8, right: 8, child: InkWell(onTap: () => setState(() => favorites.contains(v.title) ? favorites.remove(v.title) : favorites.add(v.title)), child: CircleAvatar(radius: 16, backgroundColor: Colors.black54, child: Icon(favorites.contains(v.title) ? Icons.favorite : Icons.favorite_border, size: 17, color: favorites.contains(v.title) ? Colors.redAccent : Colors.white))))])), const SizedBox(height: 9), Text(v.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)), const SizedBox(height: 4), Text('${v.category}  •  ${v.views} izlenme', style: const TextStyle(color: Colors.white54, fontSize: 11))]));
  List<VideoItem> get favoriteVideos => localVideos.where((video) => favorites.contains(video.title)).toList();

  Widget _favoritesPage() => favoriteVideos.isEmpty
      ? _simplePage(Icons.favorite_border, 'Favorilerim', 'Beğendiğin videoları kalp simgesine dokunarak burada toplayabilirsin.')
      : ListView(padding: const EdgeInsets.all(20), children: [const Text('Favorilerim', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)), const SizedBox(height: 16), ...favoriteVideos.map((video) => Card(color: const Color(0xFF171B23), child: ListTile(contentPadding: const EdgeInsets.all(8), leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(width: 82, height: 58, child: _image(video))), title: Text(video.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${video.duration} • ${video.category}'), trailing: IconButton(onPressed: () => setState(() => favorites.remove(video.title)), icon: const Icon(Icons.favorite, color: Colors.redAccent)), onTap: () => _open(video))))]);

  Widget _profilePage() => ListView(padding: const EdgeInsets.all(20), children: [Center(child: Image.asset('assets/deli_kadir_logo.png', width: 220, height: 150, fit: BoxFit.contain)), const SizedBox(height: 8), const Center(child: Text('Deli Kadir Video İzliyor', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900))), const SizedBox(height: 26), Row(children: [_statCard('Videolar', '${localVideos.length}', Icons.video_library_outlined), const SizedBox(width: 12), _statCard('Favoriler', '${favorites.length}', Icons.favorite_border), const SizedBox(width: 12), _statCard('Bildirim', '$unreadNotifications', Icons.notifications_none)]), const SizedBox(height: 24), Card(color: const Color(0xFF171B23), child: Column(children: [ListTile(leading: const Icon(Icons.sort_rounded, color: Color(0xFFFF795B)), title: const Text('Video sıralaması'), subtitle: Text(newestFirst ? 'En yeni videolar üstte' : 'En eski videolar üstte'), trailing: Switch(value: newestFirst, onChanged: (value) => setState(() => newestFirst = value))), ListTile(leading: const Icon(Icons.notifications_active_outlined, color: Color(0xFFFF795B)), title: const Text('Bildirim merkezi'), subtitle: Text(unreadNotifications == 0 ? 'Yeni bildirim yok' : '$unreadNotifications okunmamış bildirim'), onTap: _openNotifications)]))]);

  Widget _statCard(String label, String value, IconData icon) => Expanded(child: Card(color: const Color(0xFF171B23), child: Padding(padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8), child: Column(children: [Icon(icon, color: const Color(0xFFFF5B35)), const SizedBox(height: 8), Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11))]))));

  void _openNotifications() {
    setState(() { for (final item in notifications) { item.isRead = true; } });
    showModalBottomSheet<void>(context: context, isScrollControlled: true, backgroundColor: const Color(0xFF11141B), builder: (_) => SafeArea(child: SizedBox(height: MediaQuery.sizeOf(context).height * .65, child: Column(children: [Padding(padding: const EdgeInsets.fromLTRB(20, 18, 12, 8), child: Row(children: [const Expanded(child: Text('Bildirimler', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900))), TextButton(onPressed: () { setState(notifications.clear); Navigator.pop(context); }, child: const Text('Temizle'))])), const Divider(height: 1), Expanded(child: notifications.isEmpty ? const Center(child: Text('Henüz bildirimin yok.')) : ListView.builder(padding: const EdgeInsets.all(12), itemCount: notifications.length, itemBuilder: (_, index) { final item = notifications[index]; return ListTile(leading: const CircleAvatar(backgroundColor: Color(0x33FF5B35), child: Icon(Icons.notifications_active, color: Color(0xFFFF795B))), title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${item.message}\n${_notificationTime(item.date)}'), isThreeLine: true); }))]))));
  }

  String _notificationTime(DateTime date) => '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  Widget _simplePage(IconData icon, String title, String subtitle) => Center(child: Padding(padding: const EdgeInsets.all(30), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 74, color: const Color(0xFFFF5B35)), const SizedBox(height: 20), Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), const SizedBox(height: 10), Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60, fontSize: 15))])));
  void _open(VideoItem v) => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoDetail(video: v)));
}

class VideoDetail extends StatefulWidget {
  final VideoItem video;
  const VideoDetail({super.key, required this.video});
  @override State<VideoDetail> createState() => _VideoDetailState();
}

class _VideoDetailState extends State<VideoDetail> {
  late final VideoPlayerController controller;
  bool isFullScreen = false;
  @override void initState() {
    super.initState();
    controller = widget.video.localPath == null ? VideoPlayerController.networkUrl(Uri.parse('https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4')) : VideoPlayerController.file(File(widget.video.localPath!));
    controller.initialize().then((_) { if (mounted) setState(() {}); });
  }
  @override void dispose() { _exitFullScreen(); controller.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Şimdi izliyorsun'), backgroundColor: Colors.transparent, actions: [IconButton(onPressed: _toggleFullScreen, tooltip: 'Yatay tam ekran', icon: Icon(isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen))]), body: ListView(padding: const EdgeInsets.all(20), children: [ClipRRect(borderRadius: BorderRadius.circular(18), child: controller.value.isInitialized ? AspectRatio(aspectRatio: controller.value.aspectRatio, child: Stack(alignment: Alignment.center, children: [VideoPlayer(controller), IconButton(onPressed: () => setState(() => controller.value.isPlaying ? controller.pause() : controller.play()), icon: CircleAvatar(radius: 30, backgroundColor: const Color(0xDDFF5B35), child: Icon(controller.value.isPlaying ? Icons.pause : Icons.play_arrow, size: 32)))])) : Container(height: 220, color: const Color(0xFF171B23), child: const Center(child: CircularProgressIndicator(color: Color(0xFFFF5B35))))), const SizedBox(height: 20), Text(widget.video.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)), const SizedBox(height: 9), Text('${widget.video.views} izlenme  •  ${widget.video.category}', style: const TextStyle(color: Colors.white60)), const SizedBox(height: 22), Text(widget.video.description, style: const TextStyle(color: Colors.white70, height: 1.5, fontSize: 15)), const SizedBox(height: 22), Row(children: [Expanded(child: FilledButton.icon(onPressed: _enterPip, icon: const Icon(Icons.picture_in_picture_alt), label: const Text('Küçük pencerede izle'))), const SizedBox(width: 12), Expanded(child: FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.download_outlined), label: const Text('İndir'))), const SizedBox(width: 12), Expanded(child: OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.share_outlined), label: const Text('Paylaş')))])]));

  Future<void> _toggleFullScreen() async {
    if (isFullScreen) {
      await _exitFullScreen();
    } else {
      await SystemChrome.setPreferredOrientations(const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      if (mounted) setState(() => isFullScreen = true);
    }
  }

  Future<void> _exitFullScreen() async {
    await SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    if (mounted && isFullScreen) setState(() => isFullScreen = false);
  }

  Future<void> _enterPip() async {
    if (!controller.value.isInitialized) return;
    if (!controller.value.isPlaying) await controller.play();
    try {
      await const MethodChannel('deli_kadir/pip').invokeMethod<void>('enterPip');
    } on PlatformException {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bu cihazda küçük pencere modu desteklenmiyor.')));
    }
  }
}
