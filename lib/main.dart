// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter_webrtc/flutter_webrtc.dart';
// import 'package:network_info_plus/network_info_plus.dart';
// import 'package:permission_handler/permission_handler.dart';

// // Porta padrão para a comunicação de sinalização (troca de informações de chamada)
// const int signalingPort = 8080;

// void main() {
//   runApp(const VideoCallApp());
// }

// class VideoCallApp extends StatelessWidget {
//   const VideoCallApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Direct Call App',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         useMaterial3: true,
//         brightness: Brightness.dark,
//       ),
//       home: const HomeScreen(),
//     );
//   }
// }

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   final TextEditingController _ipController = TextEditingController();
//   String? _localIp;
//   ServerSocket? _serverSocket;

//   @override
//   void initState() {
//     super.initState();
//     _initialize();
//   }

//   @override
//   void dispose() {
//     _serverSocket?.close();
//     _ipController.dispose();
//     super.dispose();
//   }

//   // Inicializa o app: pede permissões e começa a escutar por chamadas
//   Future<void> _initialize() async {
//     // Solicita permissões de câmera e microfone
//     await [Permission.camera, Permission.microphone].request();
//     // Obtém o IP local
//     _localIp = await NetworkInfo().getWifiIP();
//     setState(() {});
//     // Inicia o servidor para escutar por chamadas recebidas
//     _startListeningForCalls();
//   }

//   // Inicia um ServerSocket para aguardar conexões na porta de sinalização
//   void _startListeningForCalls() async {
//     try {
//       _serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, signalingPort);
//       print('Servidor escutando em... ${_serverSocket?.address.address}:${_serverSocket?.port}');

//       _serverSocket?.listen((Socket client) {
//         print('Chamada recebida de: ${client.remoteAddress.address}');
//         // Navega para a tela de chamada recebida
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => IncomingCallScreen(callerSocket: client),
//           ),
//         );
//       });
//     } catch (e) {
//       print('Erro ao iniciar o servidor de escuta: $e');
//       _showErrorDialog('Não foi possível iniciar o serviço de escuta de chamadas. Verifique sua conexão e a porta $signalingPort.');
//     }
//   }

//   // Tenta realizar uma chamada para o IP informado
//   void _makeCall() async {
//     final String ip = _ipController.text.trim();
//     if (ip.isEmpty) {
//       _showErrorDialog('Por favor, insira um endereço IP válido.');
//       return;
//     }

//     try {
//       // Tenta se conectar ao destinatário
//       final socket = await Socket.connect(ip, signalingPort, timeout: const Duration(seconds: 5));
//       // Se conectar, navega para a tela de chamada
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => CallScreen(signalingSocket: socket, isCaller: true),
//         ),
//       );
//     } catch (e) {
//       print('Erro ao conectar: $e');
//       _showErrorDialog('Não foi possível se conectar ao IP $ip. Verifique se o endereço está correto e se o outro usuário está online.');
//     }
//   }

//   void _showErrorDialog(String message) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Erro'),
//         content: Text(message),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Chamada Direta por IP'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   children: [
//                     Text(
//                       'Seu Endereço IP:',
//                       style: Theme.of(context).textTheme.titleMedium,
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       _localIp ?? 'Obtendo IP...',
//                       style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 8),
//                     const Text(
//                       'Compartilhe este IP com quem você quer ligar.',
//                       textAlign: TextAlign.center,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 40),
//             TextField(
//               controller: _ipController,
//               keyboardType: TextInputType.text,
//               decoration: const InputDecoration(
//                 labelText: 'IP do Destinatário',
//                 hintText: 'Ex: 192.168.1.5',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             const SizedBox(height: 20),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 onPressed: _makeCall,
//                 icon: const Icon(Icons.call),
//                 label: const Text('Ligar'),
//                 style: ElevatedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   textStyle: const TextStyle(fontSize: 18),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // Tela exibida quando uma chamada é recebida
// class IncomingCallScreen extends StatelessWidget {
//   final Socket callerSocket;

//   const IncomingCallScreen({super.key, required this.callerSocket});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               'Chamada Recebida de:',
//               style: Theme.of(context).textTheme.headlineSmall,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               callerSocket.remoteAddress.address,
//               style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 40),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 ElevatedButton(
//                   onPressed: () {
//                     callerSocket.close();
//                     Navigator.pop(context);
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     shape: const CircleBorder(),
//                     padding: const EdgeInsets.all(24),
//                   ),
//                   child: const Icon(Icons.call_end, color: Colors.white),
//                 ),
//                 ElevatedButton(
//                   onPressed: () {
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => CallScreen(signalingSocket: callerSocket, isCaller: false),
//                       ),
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                     shape: const CircleBorder(),
//                     padding: const EdgeInsets.all(24),
//                   ),
//                   child: const Icon(Icons.call, color: Colors.white),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // Tela principal da chamada de vídeo
// class CallScreen extends StatefulWidget {
//   final Socket signalingSocket;
//   final bool isCaller;

//   const CallScreen({super.key, required this.signalingSocket, required this.isCaller});

//   @override
//   State<CallScreen> createState() => _CallScreenState();
// }

// class _CallScreenState extends State<CallScreen> {
//   final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
//   final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
//   RTCPeerConnection? _peerConnection;
//   MediaStream? _localStream;

//   // Configuração do WebRTC, incluindo servidores STUN para ajudar na conexão
//   final Map<String, dynamic> _iceServers = {
//     'iceServers': [
//       {'urls': 'stun:stun.l.google.com:19302'},
//       {'urls': 'stun:stun1.l.google.com:19302'},
//       {'urls': 'stun:stun2.l.google.com:19302'},
//     ]
//   };

//   @override
//   void initState() {
//     super.initState();
//     _initializeRenderersAndConnection();
//   }

//   @override
//   void dispose() {
//     _localRenderer.dispose();
//     _remoteRenderer.dispose();
//     _localStream?.getTracks().forEach((track) => track.stop());
//     _peerConnection?.close();
//     widget.signalingSocket.close();
//     super.dispose();
//   }

//   Future<void> _initializeRenderersAndConnection() async {
//     await _localRenderer.initialize();
//     await _remoteRenderer.initialize();
//     await _createPeerConnection();
//     _listenForSignalingMessages();

//     if (widget.isCaller) {
//       _createOffer();
//     }
//   }

//   // Cria a conexão Peer-to-Peer
//   Future<void> _createPeerConnection() async {
//     _peerConnection = await createPeerConnection(_iceServers, {});

//     // Pega o vídeo e áudio da câmera local
//     _localStream = await navigator.mediaDevices.getUserMedia({
//       'audio': true,
//       'video': {'facingMode': 'user'},
//     });

//     // Mostra o vídeo local na tela
//     _localRenderer.srcObject = _localStream;
//     // Adiciona as trilhas de áudio/vídeo à conexão para serem enviadas
//     _localStream?.getTracks().forEach((track) {
//       _peerConnection?.addTrack(track, _localStream!);
//     });

//     // Escuta por novas trilhas de mídia vindas do outro usuário
//     _peerConnection?.onTrack = (RTCTrackEvent event) {
//       if (event.track.kind == 'video') {
//         _remoteRenderer.srcObject = event.streams[0];
//       }
//       setState(() {});
//     };

//     // Escuta por "ICE candidates", que são as rotas de conexão
//     _peerConnection?.onIceCandidate = (RTCIceCandidate candidate) {
//       // Envia o candidate para o outro usuário
//       _sendSignalingMessage({'type': 'candidate', 'candidate': candidate.toMap()});
//     };
//   }

//   // Escuta por mensagens de sinalização (ofertas, respostas, candidates)
//   void _listenForSignalingMessages() {
//     widget.signalingSocket.listen(
//       (data) {
//         final message = jsonDecode(String.fromCharCodes(data));
//         final type = message['type'];

//         switch (type) {
//           case 'offer':
//             _handleOffer(RTCSessionDescription(message['sdp'], message['type']));
//             break;
//           case 'answer':
//             _handleAnswer(RTCSessionDescription(message['sdp'], message['type']));
//             break;
//           case 'candidate':
//             _handleAddCandidate(RTCIceCandidate(
//               message['candidate']['candidate'],
//               message['candidate']['sdpMid'],
//               message['candidate']['sdpMLineIndex'],
//             ));
//             break;
//         }
//       },
//       onDone: () {
//         print('Conexão de sinalização fechada.');
//         _hangUp();
//       },
//       onError: (error) {
//         print('Erro na sinalização: $error');
//         _hangUp();
//       },
//       cancelOnError: true,
//     );
//   }

//   // Envia uma mensagem de sinalização para o outro usuário via Socket
//   void _sendSignalingMessage(Map<String, dynamic> message) {
//     widget.signalingSocket.write(jsonEncode(message));
//   }

//   // Quem liga, cria uma oferta
//   Future<void> _createOffer() async {
//     final RTCSessionDescription offer = await _peerConnection!.createOffer();
//     await _peerConnection!.setLocalDescription(offer);
//     _sendSignalingMessage({'type': 'offer', 'sdp': offer.sdp});
//   }

//   // Quem recebe, lida com a oferta e cria uma resposta
//   Future<void> _handleOffer(RTCSessionDescription offer) async {
//     await _peerConnection!.setRemoteDescription(offer);
//     final RTCSessionDescription answer = await _peerConnection!.createAnswer();
//     await _peerConnection!.setLocalDescription(answer);
//     _sendSignalingMessage({'type': 'answer', 'sdp': answer.sdp});
//   }

//   // Quem ligou, lida com a resposta
//   Future<void> _handleAnswer(RTCSessionDescription answer) async {
//     await _peerConnection!.setRemoteDescription(answer);
//   }

//   // Adiciona um ICE candidate recebido
//   Future<void> _handleAddCandidate(RTCIceCandidate candidate) async {
//     await _peerConnection!.addCandidate(candidate);
//   }

//   void _hangUp() {
//     // Fecha a conexão e volta para a tela inicial
//     if (mounted) {
//       Navigator.pop(context);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Vídeo do outro usuário (ocupa a tela toda)
//           Positioned.fill(
//             child: RTCVideoView(_remoteRenderer, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover),
//           ),
//           // Sua câmera (em um quadrado menor)
//           Positioned(
//             right: 20,
//             top: 20,
//             child: SizedBox(
//               width: 120,
//               height: 160,
//               child: RTCVideoView(_localRenderer, mirror: true, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover),
//             ),
//           ),
//           // Botão de encerrar chamada
//           Positioned(
//             bottom: 40,
//             left: 0,
//             right: 0,
//             child: Center(
//               child: ElevatedButton(
//                 onPressed: _hangUp,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.red,
//                   shape: const CircleBorder(),
//                   padding: const EdgeInsets.all(24),
//                 ),
//                 child: const Icon(Icons.call_end, color: Colors.white, size: 36),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Direct Call App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String _localIP = 'Carregando...';
  String _targetIP = '';
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _getLocalIP();
    _requestPermissions();
  }

  Future<void> _getLocalIP() async {
    try {
      final info = NetworkInfo();
      final wifiIP = await info.getWifiIP();
      setState(() {
        _localIP = wifiIP ?? 'IP não encontrado';
      });
    } catch (e) {
      setState(() {
        _localIP = 'Erro: $e';
      });
    }
  }

  Future<void> _requestPermissions() async {
    await Permission.camera.request();
    await Permission.microphone.request();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Direct Call App'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Seu IP Local:',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              _localIP,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 40),
            TextField(
              controller: _textController,
              decoration: InputDecoration(
                labelText: 'IP do destinatário',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _targetIP = value;
                });
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _targetIP.isNotEmpty
                  ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Tentando conectar com $_targetIP'),
                        ),
                      );
                    }
                  : null,
              child: Text('Iniciar Chamada'),
            ),
          ],
        ),
      ),
    );
  }
}
