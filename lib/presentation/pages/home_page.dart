import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:movieapp/data/datasources/movie_remote_data_source.dart';
import 'package:movieapp/domain/entities/movie.dart';
import 'package:movieapp/domain/entities/video.dart';
import 'package:movieapp/domain/entities/watch_provider.dart';
import 'package:movieapp/presentation/pages/video_player_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  late Future<List<Movie>> upcomingMovies;
  late Future<List<Movie>> popularMovies;
  late Future<List<Movie>> topRatedMovies;

  @override
  void initState() {
    super.initState();
    upcomingMovies = MovieRemoteDataSource().getUpcomingMovies();
    popularMovies = MovieRemoteDataSource().getPopularMovies();
    topRatedMovies = MovieRemoteDataSource().getTopRatedMovies();
  }

void _playVideo(Movie movie) async {
    try {
     
      List<WatchProvider> providers = await MovieRemoteDataSource().getMovieWatchProviders(movie.id);
      if (providers.isNotEmpty) {
  
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Free Streaming Options'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: providers.map((provider) {
                return ListTile(
                  title: Text(provider.providerName),
                  onTap: () async {
                    Navigator.of(context).pop();
                    final url = 'https://www.${provider.providerName.toLowerCase().replaceAll(' ', '')}.com';
                    if (await canLaunchUrl(Uri.parse(url))) {
                      await launchUrl(Uri.parse(url));
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Could not open ${provider.providerName}')),
                      );
                    }
                  },
                );
              }).toList(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel'),
              ),
            ],
          ),
        );
        return;
      } 

      List<Video> videos = await MovieRemoteDataSource().getMovieVideos(movie.id);
      if (videos.isNotEmpty) {
        Video trailer = videos.firstWhere(
          (video) => video.type == 'Trailer' && video.site == 'YouTube',
          orElse: () => videos.first,
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoPlayerScreen(videoKey: trailer.key),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No video available for this movie')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failing to load video')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('Movies'),
        leading: IconButton(onPressed: () {}, icon: const Icon(Icons.menu)),
        actions: [
          IconButton(
            icon: Icon(Icons.search_rounded),
            onPressed: () {
              
            },
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications)),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Upcoming Movies", style: TextStyle(color: Colors.white)),

              SizedBox(height: 10),

              FutureBuilder(
                future: upcomingMovies,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final movies = snapshot.data!;

                  return CarouselSlider.builder(
                    itemCount: movies.length,
                    itemBuilder: (context, index, movieIndex) {
                      final movie = movies[index];
                      return Container(
                        width: double.infinity,
                        margin: EdgeInsets.symmetric(horizontal: 5.0),
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Image.network(
                          "https://image.tmdb.org/t/p/original/${movie.backDropPath}",
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                    options: CarouselOptions(
                      height: 200.0,
                      autoPlay: true,
                      enlargeCenterPage: true,
                      autoPlayInterval: const Duration(seconds: 3),
                      aspectRatio: 1.4,
                    ),
                  );
                },
              ),

              SizedBox(height: 20),
              Text("Popular Movies", style: TextStyle(color: Colors.white)),

              Container(
                margin: EdgeInsets.symmetric(vertical: 10),
                height: 200,
                child: FutureBuilder(
                  future: popularMovies,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final movies = snapshot.data!;

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: movies.length,
                      itemBuilder: (context, index) {
                        final movie = movies[index];
                        return GestureDetector(
                          onTap: () => _playVideo(movie),
                          child: Container(
                            width: 120,
                            margin: EdgeInsets.symmetric(horizontal: 5.0),
                            child: Column(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8.0),
                                    child: Image.network(
                                      "https://image.tmdb.org/t/p/w500/${movie.posterPath}",
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  movie.title,
                                  style: TextStyle(color: Colors.white),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              SizedBox(height: 20),

              Text("Top Rated Movies", style: TextStyle(color: Colors.white)),

              Container(
                margin: EdgeInsets.symmetric(vertical: 10),
                height: 200,
                child: FutureBuilder(
                  future: topRatedMovies,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final movies = snapshot.data!;

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: movies.length,
                      itemBuilder: (context, index) {
                        final movie = movies[index];
                        return GestureDetector(
                          onTap: () => _playVideo(movie),
                          child: Container(
                            width: 120,
                            margin: EdgeInsets.symmetric(horizontal: 5.0),
                            child: Column(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8.0),
                                    child: Image.network(
                                      "https://image.tmdb.org/t/p/w500/${movie.posterPath}",
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  movie.title,
                                  style: TextStyle(color: Colors.white),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
