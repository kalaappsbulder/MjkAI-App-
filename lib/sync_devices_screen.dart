import 'package:flutter/material.dart';

const _bg = Color(0xFF030306), _cyan = Color(0xFF38D9FF), _violet = Color(0xFF9B68FF), _muted = Color(0xFF9B96A8);

class SyncDevicesScreen extends StatefulWidget {
  const SyncDevicesScreen({super.key});
  @override
  State<SyncDevicesScreen> createState() => _SyncDevicesScreenState();
}

class _SyncDevicesScreenState extends State<SyncDevicesScreen> {
  bool syncChats=true, syncMemory=true, syncSettings=true, syncModels=false;
  void notice(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s),backgroundColor: const Color(0xFF29223D)));
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor:_bg,
    appBar:AppBar(backgroundColor:_bg,elevation:0,leading:IconButton(onPressed:()=>Navigator.maybePop(context),icon:const Icon(Icons.arrow_back,color:Colors.white)),title:const Text('Sync & Devices',style:TextStyle(color:Colors.white))),
    body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
      const Text('My Devices',style:TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.bold)),
      const SizedBox(height:5),const Text('Manage connected devices and sync preferences.',style:TextStyle(color:_muted,fontSize:13)),
      const SizedBox(height:18),
      _card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Row(children:[Icon(Icons.cloud_sync,color:_cyan,size:27),SizedBox(width:10),Text('Cloud Sync',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),Spacer(),Text('Not connected',style:TextStyle(color:_muted,fontSize:11))]),
        const SizedBox(height:8),const Text('Conversations and preferences can sync when online.',style:TextStyle(color:_muted,fontSize:11)),
        const SizedBox(height:12),_button('Sync Now',Icons.sync,()=>notice('Cloud sync service is not connected yet.')),
      ])),
      const SizedBox(height:18),_heading('CONNECTED DEVICES'),
      _card(Column(children:[
        _device(Icons.smartphone,'This Phone','Current device • Online','CURRENT',[
          _metric(Icons.battery_full,'Battery','Live data pending'),_metric(Icons.location_on_outlined,'Location','Permission required'),
          _metric(Icons.wifi,'Network','Live data pending'),_metric(Icons.access_time,'Last active','Current session'),
        ],[
          _button('Ring Device',Icons.volume_up,()=>notice('Ring command requires device integration.')),
          _button('Locate',Icons.my_location,()=>notice('Location requires your permission and device services.')),
          _button('Sync',Icons.sync,()=>notice('Sync service is not connected yet.')),
          _button('Disconnect',Icons.link_off,()=>_confirmDisconnect('This Phone')),
        ]),
        const Divider(color:Color(0xFF302A40),height:26),
        _device(Icons.laptop,'My Computer','Not currently online','OFFLINE',[],[
          _button('View Details',Icons.info_outline,()=>notice('No live computer session is available.')),
          _button('Disconnect',Icons.link_off,()=>_confirmDisconnect('My Computer')),
        ]),
      ])),
      const SizedBox(height:18),_heading('SYNC OPTIONS'),
      _card(Column(children:[
        _toggle('Chats & Conversations',syncChats,(v)=>setState(()=>syncChats=v)),
        _toggle('Memory & Preferences',syncMemory,(v)=>setState(()=>syncMemory=v)),
        _toggle('App Settings',syncSettings,(v)=>setState(()=>syncSettings=v)),
        _toggle('Model Settings',syncModels,(v)=>setState(()=>syncModels=v)),
      ])),
      const SizedBox(height:18),_heading('DEVICE PAIRING'),
      _card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Connect a new phone or computer',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w600)),
        const SizedBox(height:5),const Text('Pair another device to access your MJKAI account.',style:TextStyle(color:_muted,fontSize:11)),
        const SizedBox(height:12),_button('Connect New Device',Icons.add_link,()=>notice('Secure device pairing will be enabled with account authentication.')),
        const SizedBox(height:12),const Text('New pairing requests will appear here for your approval.',style:TextStyle(color:_muted,fontSize:10)),
      ])),
      const SizedBox(height:18),_heading('SECURITY & REMOTE ACTIONS'),
      _card(Column(children:[
        _action(Icons.shield_outlined,'Remote Lock','Lock a supported connected device',()=>notice('Remote lock is not integrated yet.')),
        _action(Icons.logout,'Sign Out Device','Revoke a device session',()=>notice('Remote sign-out requires account session integration.')),
        _action(Icons.location_on_outlined,'Location Permission','Manage device location access',()=>notice('Location permission is controlled by device settings.')),
      ])),
      const SizedBox(height:20),const Center(child:Text('MJKAI • YOUR PERSONAL AI',style:TextStyle(color:Color(0xFF6F687D),fontSize:10,letterSpacing:1.2))),
    ])));
  BoxDecoration _decoration()=>BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF171522),Color(0xFF0C0C13),Color(0xFF11101A)]),borderRadius:BorderRadius.circular(19),border:Border.all(color:const Color(0xFF33294A)),boxShadow:const[BoxShadow(color:Color(0x553D2B67),blurRadius:15,offset:Offset(0,6))]);
  Widget _card(Widget child)=>Container(padding:const EdgeInsets.all(14),decoration:_decoration(),child:child);
  Widget _heading(String s)=>Padding(padding:const EdgeInsets.only(left:4,bottom:9),child:Text(s,style:const TextStyle(color:Color(0xFFB9A4E9),fontSize:11,fontWeight:FontWeight.bold,letterSpacing:1.1)));
  Widget _metric(IconData i,String t,String v)=>Row(children:[Icon(i,color:_cyan,size:17),const SizedBox(width:7),Expanded(child:Text(t,style:const TextStyle(color:Colors.white,fontSize:11))),Text(v,style:const TextStyle(color:_muted,fontSize:10))]);
  Widget _device(IconData icon,String name,String subtitle,String status,List<Widget> metrics,List<Widget> actions)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Icon(icon,color:_cyan,size:27),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(name,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),Text(subtitle,style:const TextStyle(color:_muted,fontSize:10))])),Text(status,style:TextStyle(color:status=='CURRENT'?const Color(0xFF00D9A6):_muted,fontSize:9,fontWeight:FontWeight.bold))]),
    if(metrics.isNotEmpty)...[const SizedBox(height:14),...metrics.map((m)=>Padding(padding:const EdgeInsets.symmetric(vertical:5),child:m))],
    const SizedBox(height:12),Wrap(spacing:8,runSpacing:8,children:actions),
  ]);
  Widget _button(String label,IconData icon,VoidCallback tap)=>OutlinedButton.icon(onPressed:tap,icon:Icon(icon,size:15),label:Text(label,style:const TextStyle(fontSize:10)),style:OutlinedButton.styleFrom(foregroundColor:_cyan,side:const BorderSide(color:Color(0xFF3A5270)),padding:const EdgeInsets.symmetric(horizontal:10,vertical:9)));
  Widget _toggle(String label,bool value,ValueChanged<bool> change)=>Row(children:[Expanded(child:Text(label,style:const TextStyle(color:Colors.white,fontSize:12))),Switch.adaptive(value:value,activeColor:_cyan,onChanged:change)]);
  Widget _action(IconData icon,String title,String sub,VoidCallback tap)=>ListTile(contentPadding:EdgeInsets.zero,leading:Icon(icon,color:_cyan),title:Text(title,style:const TextStyle(color:Colors.white,fontSize:12)),subtitle:Text(sub,style:const TextStyle(color:_muted,fontSize:10)),trailing:const Icon(Icons.chevron_right,color:_muted),onTap:tap);
  Future<void> _confirmDisconnect(String name)async{final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(backgroundColor:const Color(0xFF171522),title:const Text('Disconnect device?',style:TextStyle(color:Colors.white)),content:Text('Disconnect $name from this account?',style:const TextStyle(color:_muted)),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Continue'))]));if(ok==true&&mounted)notice('Device disconnection requires live session management.');}
}
