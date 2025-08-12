import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'Post.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});
  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  final controller = ScrollController();
  List<Post> posts= [];
  int page = 1;
  bool haseMore = true;
  @override
  void initState() {
    super.initState();
    getData();
    controller.addListener(() {
      if(controller.position.maxScrollExtent == controller.offset){
        getData();
      }
    },);
  }
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        controller: controller,
        itemCount: posts.length+1,
        itemBuilder: (context, index) {
          if(index<posts.length){
            return ListTile(title: Text(posts[index].title));
          }else{
            return Center(child: haseMore ? CircularProgressIndicator() : Text('Have no more data'));
          }
        },
      ),
    );
  }

  void getData() async {
    final limit = 20;
    try {
      final uri = Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=$limit&_page=$page');
      final response = await get(uri).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final List<dynamic> list = json.decode(response.body);
        final remote = list
            .map((e) => Post.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        setState(() {
          page++;
          if(remote.length<limit){
            haseMore = false;
          }
          posts.addAll(remote);
        });;
      }
    } catch (e) {
      print("Fatal error in getData: $e");
    }
  }
}
