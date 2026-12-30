import 'dart:async';
import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/social_service.dart';
import '../theme/app_theme.dart';
import '../widgets/post_card.dart';
import 'topic_feed_screen.dart';
import 'communities_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  Future<List<Map<String,dynamic>>>? _topicsFuture;
  Map<String,dynamic>? _results;
  bool _searching = false;
  String? _searchError;
  String _query = '';
  static const _suggested = [
    ('Late night thoughts','The thoughts that visit after dark.',Icons.nightlight_round,Color(0xFF554078)),
    ('Relationships','The complicated, beautiful human stuff.',Icons.favorite_border,Color(0xFF75445E)),
    ('Personal growth','Small steps, honest progress.',Icons.spa_outlined,Color(0xFF3E655C)),
    ('Confessions','Share what you have been holding in.',Icons.masks_outlined,Color(0xFF66518C)),
    ('Creativity','Ideas, experiments and unfinished things.',Icons.auto_awesome_outlined,Color(0xFF455D82)),
    ('Life','Everything in between.',Icons.public,Color(0xFF78603E)),
  ];

  @override void initState(){super.initState();_topicsFuture=SocialService.instance.getTopics();}
  @override void dispose(){_debounce?.cancel();_search.dispose();super.dispose();}

  void _onSearch(String value){
    _debounce?.cancel();
    final q=value.trim();
    setState((){_query=q;_searchError=null;if(q.length<2){_results=null;_searching=false;}else _searching=true;});
    if(q.length<2)return;
    _debounce=Timer(const Duration(milliseconds:350),()async{
      try{final result=await SocialService.instance.search(q);if(!mounted||_query!=q)return;setState((){_results=result;_searching=false;});}
      catch(e){if(!mounted||_query!=q)return;setState((){_searchError=SocialService.readableError(e);_searching=false;});}
    });
  }

  @override Widget build(BuildContext context){
    final searching=_query.length>=2;
    return ListView(padding:const EdgeInsets.fromLTRB(20,10,20,28),children:[
      const Text('Find your corner.',style:TextStyle(fontSize:25,fontWeight:FontWeight.w900,letterSpacing:-.7)),
      const SizedBox(height:6),
      const Text('Discover people and conversations that feel like you.',style:TextStyle(color:AppTheme.muted,fontSize:12)),
      const SizedBox(height:14),
      InkWell(borderRadius:BorderRadius.circular(17),onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const CommunitiesScreen())),child:Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:13),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF39264F),Color(0xFF211A30)]),borderRadius:BorderRadius.circular(17),border:Border.all(color:AppTheme.line)),child:Row(children:[const Icon(Icons.diversity_3_rounded,color:AppTheme.lavender,size:23),const SizedBox(width:11),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Explore communities',style:TextStyle(fontWeight:FontWeight.w800,fontSize:12)),SizedBox(height:3),Text('Find your people and join a conversation.',style:TextStyle(color:AppTheme.muted,fontSize:10))])),const Icon(Icons.arrow_forward_rounded,color:AppTheme.muted,size:17)])),
      const SizedBox(height:19),
      TextField(controller:_search,onChanged:_onSearch,textInputAction:TextInputAction.search,
        decoration:InputDecoration(prefixIcon:const Icon(Icons.search_rounded),hintText:'Search people or conversations',
          suffixIcon:_query.isEmpty?null:IconButton(onPressed:(){_search.clear();_onSearch('');},icon:const Icon(Icons.close_rounded)))),
      const SizedBox(height:22),
      if (searching)
        _searchResults()
      else
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        Row(children:[const Expanded(child:Text('EXPLORE TOPICS',style:TextStyle(color:AppTheme.muted,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.2))),TextButton(onPressed:()=>setState(()=>_topicsFuture=SocialService.instance.getTopics()),child:const Text('Refresh',style:TextStyle(fontSize:11)))]),
        const SizedBox(height:9),
        FutureBuilder<List<Map<String,dynamic>>>(future:_topicsFuture,builder:(context,snapshot){
          final rows=snapshot.data??[];
          final topicNames=rows.isEmpty?_suggested.map((e)=>e.$1).toList():rows.map((e)=>e['topic']?.toString()??'General').toList();
          if(snapshot.connectionState==ConnectionState.waiting&&rows.isEmpty)return const Padding(padding:EdgeInsets.all(24),child:Center(child:CircularProgressIndicator(color:AppTheme.lavender)));
          return Column(children:topicNames.map((name){
            final index=_suggested.indexWhere((x)=>x.$1.toLowerCase()==name.toLowerCase());
            final style=index<0?_suggested[5]:_suggested[index];
            final count=rows.firstWhere((x)=>(x['topic']?.toString()??'').toLowerCase()==name.toLowerCase(),orElse:()=>{});
            return Container(margin:const EdgeInsets.only(bottom:10),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(18),border:Border.all(color:AppTheme.line)),
              child:ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:13,vertical:5),
                leading:Container(width:44,height:44,decoration:BoxDecoration(color:style.$4.withValues(alpha:.22),borderRadius:BorderRadius.circular(14)),child:Icon(style.$3,color:const Color(0xFFD7C2FF))),
                title:Text(name,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w800)),
                subtitle:Text(rows.isEmpty?style.$2:'${count['post_count']??0} conversations',style:const TextStyle(color:AppTheme.muted,fontSize:10)),
                trailing:const Icon(Icons.chevron_right_rounded,color:AppTheme.muted),
                onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>TopicFeedScreen(topic:name))),
              ));
          }).toList());
        }),
        const SizedBox(height:15),
        Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF302044),Color(0xFF211A30)]),borderRadius:BorderRadius.circular(20),border:Border.all(color:AppTheme.line)),
          child:const Row(children:[Icon(Icons.auto_awesome_rounded,color:AppTheme.lavender,size:24),SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('A thought can start anywhere.',style:TextStyle(fontWeight:FontWeight.w800,fontSize:13)),SizedBox(height:4),Text('Find a topic, join the conversation, and let your voice be heard.',style:TextStyle(color:AppTheme.muted,fontSize:11,height:1.4))]))])),
          ],
        ),
    ]);
  }

  Widget _searchResults(){
    if(_searching)return const Padding(padding:EdgeInsets.all(35),child:Center(child:CircularProgressIndicator(color:AppTheme.lavender)));
    if(_searchError!=null)return _empty(Icons.cloud_off_outlined,'Search unavailable',_searchError!);
    if(_results==null)return const SizedBox.shrink();
    final users=(_results!['users'] as List<Map<String,dynamic>>?)??[];
    final posts=(_results!['posts'] as List<SpookyPost>?)??[];
    if(users.isEmpty&&posts.isEmpty)return _empty(Icons.search_off_rounded,'No matches yet','Try another username or a different phrase.');
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      if(users.isNotEmpty)...[
        const Text('PEOPLE',style:TextStyle(color:AppTheme.muted,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.2)),
        const SizedBox(height:10),
        ...users.map((user)=>_person(user)),
        const SizedBox(height:18),
      ],
      if(posts.isNotEmpty)...[
        const Text('CONVERSATIONS',style:TextStyle(color:AppTheme.muted,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.2)),
        const SizedBox(height:10),
        ...posts.map((post)=>PostCard(post:post,onLike:(active)=>_reaction(post,active))),
      ],
    ]);
  }

  Future<void> _reaction(SpookyPost post,bool active)async{
    try{await SocialService.instance.setReaction(post.id,active);}
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(SocialService.readableError(e))));}
  }

  Widget _person(Map<String,dynamic> user){
    final id=user['user_id']?.toString()??'';
    final username=user['username']?.toString()??'unknown';
    final display=user['display_name']?.toString()??'';
    return Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(16),border:Border.all(color:AppTheme.line)),
      child:ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:13,vertical:3),
        leading:CircleAvatar(backgroundColor:AppTheme.violet.withValues(alpha:.25),child:Text(username.isEmpty?'?':username[0].toUpperCase(),style:const TextStyle(color:AppTheme.lavender,fontWeight:FontWeight.w800))),
        title:Text(display.isNotEmpty?display:'@$username',style:const TextStyle(fontSize:12,fontWeight:FontWeight.w800)),
        subtitle:Text('@$username',style:const TextStyle(color:AppTheme.muted,fontSize:10)),
        trailing:OutlinedButton(onPressed:id.isEmpty?null:()async{try{final active=await SocialService.instance.setFollow(id,user['is_following']!=true);if(mounted)setState(()=>user['is_following']=active);}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(SocialService.readableError(e))));}},
          style:OutlinedButton.styleFrom(visualDensity:VisualDensity.compact,side:const BorderSide(color:AppTheme.line)),child:Text(user['is_following']==true?'Following':'Follow',style:const TextStyle(fontSize:10))),
      ));
  }

  Widget _empty(IconData icon,String title,String message)=>Padding(padding:const EdgeInsets.symmetric(vertical:42,horizontal:20),child:Column(children:[Icon(icon,size:34,color:AppTheme.lavender),const SizedBox(height:12),Text(title,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w800)),const SizedBox(height:6),Text(message,textAlign:TextAlign.center,style:const TextStyle(color:AppTheme.muted,fontSize:12,height:1.5))]));
}
