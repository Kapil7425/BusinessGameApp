import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:new_business_game/dice_code.dart';
import 'package:new_business_game/homeScreen.dart';
import 'package:new_business_game/splash_screen.dart';
import 'package:provider/provider.dart';
import 'dice_provider.dart';
import 'package:flutter/services.dart';

void main() async{

  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(
    ChangeNotifierProvider(
      create: (_) => DiceProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  final bool isComputer;
  const GameScreen(
      {super.key, this.isComputer=false}
      );

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin{

  final GlobalKey<DiceWebViewState> diceKey = GlobalKey();

  late AnimationController _controller;
  late Animation<Offset> leftArrowAnim;
  late Animation<Offset> rightArrowAnim;


  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    leftArrowAnim = Tween<Offset>(
      begin: const Offset(-0.5, 0),
      end: const Offset(0, 0),
    ).animate(_controller);

    rightArrowAnim = Tween<Offset>(
      begin: const Offset(0.5, 0),
      end: const Offset(0, 0),
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  final AudioPlayer player = AudioPlayer();

  void checkTurn() {

    if (!player_1_playing) {

      Future.delayed(const Duration(milliseconds: 700), () {
        diceKey.currentState?.rollDiceFromFlutter();

        player.play(
          AssetSource('dice/dice.mp3'),
        );

      });
    }
  }

  List<Offset> path = [];
  List<Offset> greenPurchase=[];
  List<Offset> bluePurchase=[];

   double boardW=0;
   double boardH=0;



   bool initialPositionSet=false;

  List<int>greenRentCalculation=List.filled(24, 0);

  List<int>blueRentCalculation=List.filled(24, 0);

  int blueCurrentTile=12;

  bool player_1_playing=true;

  int currentTile = 0;
  bool isMoving = false;


  double topPosition = 0;
  double leftPosition = 0;

  double topBluePosition = 0;
  double leftBluePosition = 0;

  int rotate=0;
  int blueAeroplanerotate=2;

  num Player1Amount=2500;
  num Player2Amount=2500;

  bool isRolling=false;

  String? BuySellImage;

  String? tempImage;
  void displayimage(String photopath) {
    setState(() {
      tempImage = photopath;
    });

    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        tempImage = null;
      });
    });
  }

  Future<void> openGuessGame ({int rotation=0}) async{

    bool? guess= await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context){
      return RotatedBox(
        quarterTurns: rotation,
        child: Align(
          alignment: Alignment.center,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            backgroundColor: Colors.yellow.shade100,
            insetPadding: EdgeInsets.symmetric(horizontal: 90),
            child: Container(
              padding: EdgeInsets.all(16),
              height: 335,
              child: Column(
                children: [
                  Spacer(),
                  Image.asset("assets/image/guessGameImg.jpeg"),
                  Spacer(),
                  Row(
                    children: [
                      Expanded(child:
                        ElevatedButton(onPressed: (){
                          Navigator.pop(context,true);
                          if(player_1_playing==false){
                            Player1Amount=Player1Amount-500;
                          }
                          else{
                            Player2Amount=Player2Amount-500;
                          }
                          player.play(
                            AssetSource('sound/play.mp3')
                          );
                          setState(() {

                          });
                          },
                            child: Text("Play")
                        )
                      ),
                      Expanded(child: ElevatedButton(onPressed: (){
                        Navigator.pop(context,false);
                        player.play(
                          AssetSource('sound/skip.mp3')
                        );
                      }, child: Text("Skip")))
                    ],
                  ),
                  Spacer()
                ]
              ),
            ),
          ),
        ),
      );
    });

    if(guess==true){
      await Future.delayed(Duration(milliseconds: 200));
      int predictedValue=Random().nextInt(5)+1;
      int? guessValue= await showDialog<int>(
        context: context,
        barrierDismissible: false,
        builder: (context) {

          return RotatedBox(
            quarterTurns: rotation,
            child: Align(
              alignment: Alignment.center,
              child: Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                backgroundColor: Colors.yellow.shade100,
                insetPadding: EdgeInsets.symmetric(horizontal: 80),
                child: Container(
                  padding: EdgeInsets.all(16),
                  height: 250,
                  child: Column(
                    children: [
                      Expanded(
                          flex: 1,
                          child: Container(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: InkWell(
                                      onTap: (){
                                        Navigator.pop(context,1);
                                      },
                                      child: CircleAvatar(
                                        radius: 30,
                                        backgroundImage: AssetImage("assets/image/guess1.png"),
                                      )
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: InkWell(
                                      onTap: (){
                                        Navigator.pop(context,2);

                                      },
                                      child: CircleAvatar(
                                        radius: 30,
                                        backgroundImage: AssetImage("assets/image/guess2.png"),
                                      )
                                  ),
                                ),
                              ],
                            ),
                          )
                      ),
                      Expanded(
                          flex: 1,
                          child: Container(child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: InkWell(
                                    onTap: (){
                                      Navigator.pop(context,3);
                                    },
                                    child: CircleAvatar(
                                      radius: 30,
                                      backgroundImage: AssetImage("assets/image/guess3.png"),
                                    )
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: InkWell(
                                    onTap: (){
                                      Navigator.pop(context,4);
                                    },
                                    child: CircleAvatar(
                                      radius: 30,
                                      backgroundImage: AssetImage("assets/image/guess4.png"),
                                    )
                                ),
                              ),
                            ],
                          ),
                          )
                      ),
                      Expanded(
                          flex: 1,
                          child:  Center(
                            child:
                            InkWell(
                                onTap: (){
                                  Navigator.pop(context,5);
                                },
                                child: CircleAvatar(
                                  radius: 30,
                                  backgroundImage: AssetImage("assets/image/guess5.png"),
                                )
                            ),
                          )
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );

      if(guessValue==predictedValue){
        if(player_1_playing==false){
          Player1Amount=Player1Amount+2500;
        }
        else{
          Player2Amount=Player2Amount+2500;
        }
        await player.play(
          AssetSource('sound/win.mp3')
        );
        displayimage("assets/image/guessWin.jpg");
      }
      else{
        await player.play(
          AssetSource('sound/guessLose.mp3')
        );
        displayimage("assets/image/guessLoss.jpg");
      }
    }


  }

  String BuySell(){
    if(greenRentCalculation[currentTile]>0){
      return "Sell";
    }
    else{
      return "Buy";
    }
  }

  String BuySellBlue(){
    if(blueRentCalculation[blueCurrentTile]>0){
      return "Sell";
    }
    else{
      return "Buy";
    }
  }

  


  void showPauseMenu(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: EdgeInsets.only(top: 10,bottom: 10),
            width: boardW*0.3,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                // Resume Button
                ElevatedButton(
                  
                  onPressed: () async{
                    await player.play(
                        AssetSource('sound/skip.mp3')
                    );
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow,
                      foregroundColor: Colors.black,
                      elevation: 10, // shadow depth
                      shadowColor: Colors.black,
                      fixedSize: Size(boardW*0.35,45)
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow),
                      Text(" Resume")
                    ],
                  ),

                ),

                SizedBox(height: 15),

                // Home Button

                ElevatedButton(onPressed: ()async{
                      await player.play(
                          AssetSource('sound/skip.mp3')
                      );
                      await showDialog(
                        barrierDismissible: false,
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text("Exit Game"),
                          content: Text("Are you sure you want to exit?"),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text("No"),
                            ),
                            TextButton(
                              onPressed: (){
                                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Homescreen(),));
                              },
                              child: Text("Yes"),
                            ),
                          ],
                        ),
                      );


                    },
                      child:Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.home,color: Colors.black,),
                          Text(" Home")
                        ],
                      ) ,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow,
                        foregroundColor: Colors.black,
                        elevation: 10, // shadow depth
                        shadowColor: Colors.black,
                          fixedSize: Size(boardW*0.35,45)
                      ),

                    ),

                SizedBox(height: 15),

                // About Button

                    ElevatedButton(onPressed: ()async{
                      await player.play(
                          AssetSource('sound/skip.mp3')
                      );

                      showDialog(
                        context: context,
                        builder: (context) {
                          return Dialog(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              constraints: BoxConstraints(
                                maxHeight: MediaQuery.of(context).size.height * 0.7,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [

                                  Expanded(
                                    child: SingleChildScrollView(
                                      child: Text.rich(
                                        TextSpan(
                                          style: TextStyle(color: Colors.white, fontSize: 15),
                                          children: [

                                            TextSpan(
                                              text: "About the Game\n\n",
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            TextSpan(
                                              text:
                                              "This is a business game where players buy properties (countries), collect rent, and sell them strategically.\n\n",
                                            ),
                                            TextSpan(
                                              text:
                                              "Use smart decisions to earn money and become the richest player!\n\n",
                                              style: TextStyle(fontWeight: FontWeight.bold),
                                            ),

                                            TextSpan(
                                              text: "Game Rules\n\n",
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),


                                            TextSpan(
                                              text:
                                              "1. Winner is the player whose balance stays above zero.\n\n"
                                                  "2. Buying adds a stamp to the property.\n\n"
                                                  "3. Opponent pays rent when landing on your property.\n\n"
                                                  "4. You can sell property if needed.\n\n",
                                            ),
                                          ],
                                        ),
                                        textAlign: TextAlign.left, // cleaner readability
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 10),


                                  Text(
                                    "Thank You!!!",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.yellow,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),

                                  const SizedBox(height: 10),

                                  ElevatedButton(
                                    onPressed: () async{
                                      await player.play(
                                          AssetSource('sound/skip.mp3')
                                      );
                                      Navigator.pop(context);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      foregroundColor: Colors.white,
                                      elevation: 10, // shadow depth
                                      shadowColor: Colors.black,
                                    ),
                                    child: Text("Close"),
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow,
                          foregroundColor: Colors.black,
                          elevation: 10, // shadow depth
                          shadowColor: Colors.black,
                          fixedSize: Size(boardW*0.35,45)

                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.info,color: Colors.black,),
                          Text(' About')
                        ],
                      ),

                ),
              ],
            ),
          ),
        );
      },
    );
  }



  List<dynamic> list_of_object=
  [ "Dummy data",0,0,0,0,0,0,
    "India",3050,300,550,1600,3800,3700,
    "Nepal",3750,450,1450,2500,4050,4500,
    "Dummy data",0,0,0,0,0,0,
    "Pakistan",2100,200,1450,2500,4050,3000,
    "Iran",3200,450,1450,2500,4050,3300,
    "Dummy data",0,0,0,0,0,0,
    "Russia",2500,300,800,1650,2800,3250,
    "Dummy data",0,0,0,0,0,0,
    "China",2150,150,700,2000,3750,4000,
    "Dummy data",0,0,0,0,0,0,
    "Japan",1800,200,1150,2300,300,4500,
    "Dummy data",0,0,0,0,0,0,
    "Thiland",2500,350,550,1500,1800,2100,
    "Dummy data",0,0,0,0,0,0,
    "Australia",2025,250,1150,2500,3750,4000,
    "Dummy data",0,0,0,0,0,0,
    "France",1750,200,950,1500,2650,2500,
    "Dummy data",0,0,0,0,0,0,
    "Italy",4500,700,2000,3500,4700,5700,
    "London",3500,300,900,1750,2200,3000,
    "Dummy data",0,0,0,0,0,0,
    "US",4150,400,1650,2500,3750,3500,
    "Brazil",2500,350,1000,2500,3600,2200,

  ];

  Future<void> moveToken(List<Offset> path) async {

    if (isMoving) return;

    isMoving = true;
    await player.play(
      AssetSource('sound/jetflysound.mp3'),
    );

    int dice = context.read<DiceProvider>().diceValue;
    for (int i = 0; i < dice; i++) {
      await Future.delayed(const Duration(milliseconds: 150));

      setState(() {
        currentTile = (currentTile + 1) % path.length;
        leftPosition = path[currentTile].dx;
        topPosition = path[currentTile].dy;

        if(currentTile==6){
          rotate++;
        }
        else if(currentTile==12){
          rotate++;
        }
        else if(currentTile==18){
          rotate++;
        }
        else if(currentTile==0){
          rotate=0;
        }
      });
    }



    switch(currentTile){

      case 6:
        if(Player1Amount>=500){
          await openGuessGame();
        }
        break;

      case 18:
        player.play(
          AssetSource('sound/fine.mp3')
        );
        displayimage("assets/image/show_fine.png");
        Player1Amount=Player1Amount-500;
        if(Player1Amount<0){

          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) {

              if(widget.isComputer){

                player.play(
                    AssetSource('sound/loss.mp3')
                );

                return Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset("assets/image/lose.png"),

                      Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ElevatedButton(
                            onPressed: () async{
                              await player.play(
                                AssetSource('sound/play.mp3')
                              );
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => GameScreen(isComputer: widget.isComputer,)),
                              );
                            },

                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                elevation: 10, // shadow depth
                                shadowColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)
                                )
                            ),


                            child: const Text("Restart",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 18),),
                          )
                      )
                    ],
                );
              }

              else{
                player.play(
                  AssetSource('sound/win.mp3')
                );
                return RotatedBox(
                  quarterTurns: 2,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [

                      Image.asset("assets/image/player2Wins (1).jpg"),

                      Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ElevatedButton(
                            onPressed: () async {
                              await player.play(
                                  AssetSource('sound/play.mp3')
                              );
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => GameScreen(isComputer: widget.isComputer,)),
                              );
                            },

                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                elevation: 10, // shadow depth
                                shadowColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)
                                )
                            ),


                            child: const Text("Restart",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 18),),
                          )
                      )
                    ],
                  ),
                );
              }
            },
          );
        }
        break;

      case 8||14||21:
        player.play(
            AssetSource('sound/buy.mp3')
        );
        displayimage("assets/image/show_500.png");
        Player1Amount=Player1Amount+500;
        break;

      case 1||2||4||5||7||9||11||13||15||17||19||20||22||23:
        if(blueRentCalculation[currentTile]>0){

           showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) {

              player.play(
                AssetSource('sound/rent.mp3')
              );

              return Align(
                alignment: Alignment.center,
                child: Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  backgroundColor: Colors.yellow.shade200,
                  insetPadding: EdgeInsets.symmetric(horizontal: 90),
                  child: Container(
                    padding: EdgeInsets.all(16),
                    height: 280,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          list_of_object[0 + currentTile * 7].toString(),
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 10),
                        Text("Buy:\$" +
                            list_of_object[1 + currentTile * 7].toString(),
                          style: TextStyle(fontWeight: FontWeight.bold),),
                        Text("Rent:",
                          style: TextStyle(fontWeight: FontWeight.bold),),
                        Text("    1.\$" + list_of_object[2 + currentTile * 7]
                            .toString(),style: TextStyle(
                            color:
                            blueRentCalculation[currentTile]==2 ?
                            Colors.red : Colors.black ),
                        ),

                        Text("    2.\$" + list_of_object[3 + currentTile * 7]
                            .toString(),style: TextStyle(
                            color:
                            blueRentCalculation[currentTile]==3 ?
                            Colors.red : Colors.black ),
                        )   ,

                        Text("    3.\$" + list_of_object[4 + currentTile * 7]
                            .toString(),style: TextStyle(
                            color:
                            blueRentCalculation[currentTile]==4 ?
                            Colors.red : Colors.black ),
                        ),

                        Text("    4.\$" +
                            list_of_object[5 + currentTile * 7].toString(),style: TextStyle(
                            color:
                            blueRentCalculation[currentTile]==1 ?
                            Colors.red : Colors.black ),
                        ),

                        Text("Sell: \$" +
                            list_of_object[6 + currentTile * 7].toString(),
                          style: TextStyle(fontWeight: FontWeight.bold),),

                      ],
                    ),
                  ),
                ),
              );
            },
          );

          Future.delayed(const Duration(milliseconds: 800),(){
            Navigator.pop(context);
          });


          switch(blueRentCalculation[currentTile]){
            case 1:
              Player1Amount=Player1Amount-list_of_object[2 + currentTile * 7];
              Player2Amount=Player2Amount+list_of_object[2 + currentTile * 7];
              blueRentCalculation[currentTile]++;
              break;
            case 2:
              Player1Amount=Player1Amount-list_of_object[3 + currentTile * 7];
              Player2Amount=Player2Amount+list_of_object[3 + currentTile * 7];
              blueRentCalculation[currentTile]++;
              break;
            case 3:
              Player1Amount=Player1Amount-list_of_object[4 + currentTile * 7];
              Player2Amount=Player2Amount+list_of_object[4 + currentTile * 7];
              blueRentCalculation[currentTile]++;
              break;
            case 4:
              Player1Amount=Player1Amount-list_of_object[5 + currentTile * 7];
              Player2Amount=Player2Amount+list_of_object[5 + currentTile * 7];
              blueRentCalculation[currentTile]=1;
              break;

          }

          if(Player1Amount<0){

            Future.delayed(Duration(seconds:1),() async {
              await showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) {


                  if(widget.isComputer){
                    player.play(
                        AssetSource('sound/loss.mp3')
                    );
                    return Stack(
                      alignment: Alignment.center,
                      children: [

                        Image.asset("assets/image/lose.png"),

                        Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ElevatedButton(
                              onPressed: () async{
                                await player.play(
                                    AssetSource('sound/play.mp3')
                                );
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (context) => GameScreen(isComputer: widget.isComputer,)),
                                );
                              },

                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  elevation: 10, // shadow depth
                                  shadowColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14)
                                  )
                              ),


                              child: const Text("Restart",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 18),),
                            )
                        )
                      ],
                    );
                  }

                  else{
                    player.play(
                        AssetSource('sound/win.mp3')
                    );
                    return RotatedBox(
                      quarterTurns: 2,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [

                          Image.asset("assets/image/player2Wins (1).jpg"),

                          Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ElevatedButton(
                                onPressed: () async{
                                  await player.play(
                                      AssetSource('sound/play.mp3')
                                  );
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(builder: (context) => GameScreen(isComputer: widget.isComputer,)),
                                  );
                                },

                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                    elevation: 10, // shadow depth
                                    shadowColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14)
                                    )
                                ),


                                child: const Text("Restart",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 18),),
                              )
                          )
                        ],
                      ),
                    );
                  }
                },
              );
            });

          }

        }

        else if(Player1Amount<list_of_object[1+currentTile*7]&&greenRentCalculation[currentTile]==0){
        }
        else {
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) {
              return  Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),

                  backgroundColor: Colors.yellow.shade200,
                  insetPadding: EdgeInsets.symmetric(horizontal: 90),
                  child: Container(
                    padding: EdgeInsets.all(16),
                    height: 280,
                    child: Column(
                      // mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          list_of_object[0 + currentTile * 7].toString(),
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 10),
                        Text("Buy:\$" +
                            list_of_object[1 + currentTile * 7].toString(),
                          style: TextStyle(fontWeight: FontWeight.bold),),
                        Text("Rent:",
                          style: TextStyle(fontWeight: FontWeight.bold),),
                        Text("    1.\$" + list_of_object[2 + currentTile * 7]
                            .toString() +
                            "\n    2.\$" + list_of_object[3 + currentTile * 7]
                            .toString() +
                            "\n    3.\$" + list_of_object[4 + currentTile * 7]
                            .toString() +
                            "\n    4.\$" +
                            list_of_object[5 + currentTile * 7].toString()
                        ),
                        Text("Sell: \$" +
                            list_of_object[6 + currentTile * 7].toString(),
                          style: TextStyle(fontWeight: FontWeight.bold),),
                        SizedBox(height: 20),
                        Row(
                          children: [

                            Spacer(),

                            ElevatedButton(
                              onPressed: () async{
                                if (greenRentCalculation[currentTile]>0) {
                                  Player1Amount = Player1Amount +
                                      list_of_object[6 + currentTile * 7];
                                  greenRentCalculation[currentTile]=0;
                                  greenPurchase.remove(Offset(leftPosition, topPosition));

                                }
                                else {
                                  await player.play(
                                      AssetSource('sound/stamp.mp3')
                                  );
                                  Player1Amount = Player1Amount -
                                      list_of_object[1 + currentTile * 7];
                                  greenRentCalculation[currentTile]=1;
                                  greenPurchase.add(Offset(leftPosition, topPosition));
                                }

                                Navigator.pop(context);

                                setState(() 
                                
                                {
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.greenAccent,
                                foregroundColor: Colors.black,
                                shadowColor: Colors.black,
                                splashFactory:InkSplash.splashFactory,
                              ),
                              child: Text(
                                  BuySell()
                              ),
                            ),

                            Spacer(),
                            Spacer(),

                            ElevatedButton(
                              onPressed: () async{
                                Navigator.pop(context);
                                await player.play(
                                    AssetSource('sound/skip.mp3')
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.greenAccent,
                                  foregroundColor: Colors.black,
                                  shadowColor: Colors.black,
                                  splashFactory:InkSplash.splashFactory
                              ),
                              child: Text("Skip"),
                            ),

                            Spacer(),
                          ],
                        )
                      ],
                    ),
                  ),
                );
            },
          );
        }

        break;

      case 3||10||16:
        player.play(
            AssetSource('sound/buy.mp3')
        );
        displayimage("assets/image/show_1000.png");
        Player1Amount=Player1Amount+1000;

        break;

    }
    isMoving = false;

    setState(() {
      player_1_playing=false;
    });

    if(widget.isComputer==true&&Player1Amount>=0){
      checkTurn();
    }

  }

  Future<void> moveBlueToken(List<Offset> path) async {
    if (isMoving) return;
    isMoving = true;
    await player.play(
      AssetSource('sound/jetflysound.mp3'),
    );

    int dice = context.read<DiceProvider>().diceValue;
    for (int i = 0; i < dice; i++) {
      await Future.delayed(const Duration(milliseconds: 150));

      setState(() {
        blueCurrentTile = (blueCurrentTile + 1) % path.length;
        leftBluePosition = path[blueCurrentTile].dx;
        topBluePosition = path[blueCurrentTile].dy;

        if(blueCurrentTile==6){
          blueAeroplanerotate++;
        }
        else if(blueCurrentTile==12){
          blueAeroplanerotate++;
        }
        else if(blueCurrentTile==18){
          blueAeroplanerotate++;
        }
        else if(blueCurrentTile==0){
          blueAeroplanerotate=0;
        }
      });
    }

    switch(blueCurrentTile){

      case 6:
        if(widget.isComputer){

        }
        else if(Player2Amount>=500){
          await openGuessGame(rotation: 2);
        }
        break;

      case 18:
        player.play(
          AssetSource('sound/fine.mp3')
        );
      displayimage("assets/image/show_fine.png");
      Player2Amount=Player2Amount-500;
      if(Player2Amount<0){
        player.play(
          AssetSource('sound/win.mp3')
        );
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return Stack(
              alignment: Alignment.center,
              children: [

                Image.asset("assets/image/player1Wins (1).jpg"),

                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    onPressed: () async{
                      await player.play(
                          AssetSource('sound/play.mp3')
                      );
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => GameScreen(isComputer: widget.isComputer,)),
                      );
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      elevation: 10, // shadow depth
                      // shadowColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)
                      )
                    ),


                    child: const Text("Restart",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 18),),
                  ),
                )
              ],
            );
          },
        );
      }
      break;

      case 3||10||16:
        player.play(
            AssetSource('sound/buy.mp3')
        );
        displayimage("assets/image/show_1000.png");
        Player2Amount=Player2Amount+1000;
        break;

      case 8||14||21:
        player.play(
            AssetSource('sound/buy.mp3')
        );
        displayimage("assets/image/show_500.png");
        Player2Amount=Player2Amount+500;
        break;

      case 1||2||4||5||7||9||11||13||15||17||19||20||22||23:

        if(greenRentCalculation[blueCurrentTile]>0){
          player.play(
            AssetSource('sound/rent.mp3')
          );

            showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) {

              return Align(
                alignment: Alignment.center,
                child: Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  backgroundColor: Colors.yellow.shade200,
                  insetPadding: EdgeInsets.symmetric(horizontal: 90),
                  child: RotatedBox(
                    quarterTurns: 2,
                    child: Container(
                      padding: EdgeInsets.all(16),
                      height: 280,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            list_of_object[0 + blueCurrentTile * 7].toString(),
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 10),
                          Text("Buy:\$" +
                              list_of_object[1 + blueCurrentTile * 7].toString(),
                            style: TextStyle(fontWeight: FontWeight.bold),),
                          Text("Rent:",
                            style: TextStyle(fontWeight: FontWeight.bold),),
                          Text("    1.\$" + list_of_object[2 + blueCurrentTile * 7]
                              .toString(),style: TextStyle(
                              color:
                              greenRentCalculation[blueCurrentTile]==2 ?
                              Colors.red : Colors.black ),
                          ),

                          Text("    2.\$" + list_of_object[3 + blueCurrentTile * 7]
                              .toString(),style: TextStyle(
                              color:
                              greenRentCalculation[blueCurrentTile]==3 ?
                              Colors.red : Colors.black ),
                          )   ,

                          Text("    3.\$" + list_of_object[4 + blueCurrentTile * 7]
                              .toString(),style: TextStyle(
                              color:
                              greenRentCalculation[blueCurrentTile]==4 ?
                              Colors.red : Colors.black ),
                          ),

                          Text("    4.\$" +
                              list_of_object[5 + blueCurrentTile * 7].toString(),style: TextStyle(
                              color:
                              greenRentCalculation[blueCurrentTile]==1 ?
                              Colors.red : Colors.black ),
                          ),

                          Text("Sell: \$" +
                              list_of_object[6 + blueCurrentTile * 7].toString(),
                            style: TextStyle(fontWeight: FontWeight.bold),),

                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );


          Future.delayed(const Duration(seconds: 1),(){
            Navigator.pop(context);
          });

          switch(greenRentCalculation[blueCurrentTile]){
            case 1:
              Player2Amount=Player2Amount-list_of_object[2 + blueCurrentTile * 7];
              Player1Amount=Player1Amount+list_of_object[2 + blueCurrentTile * 7];
              greenRentCalculation[blueCurrentTile]++;
              break;
            case 2:
              Player2Amount=Player2Amount-list_of_object[3 + blueCurrentTile * 7];
              Player1Amount=Player1Amount+list_of_object[3 + blueCurrentTile * 7];
              greenRentCalculation[blueCurrentTile]++;
              break;
            case 3:
              Player2Amount=Player2Amount-list_of_object[4 + blueCurrentTile * 7];
              Player1Amount=Player1Amount+list_of_object[4 + blueCurrentTile * 7];
              greenRentCalculation[blueCurrentTile]++;
              break;
            case 4:
              Player2Amount=Player2Amount-list_of_object[5 + blueCurrentTile * 7];
              Player1Amount=Player1Amount+list_of_object[5 + blueCurrentTile * 7];
              greenRentCalculation[blueCurrentTile]=1;
              break;

          }

          if(Player2Amount<0){
            player.play(
              AssetSource('sound/win.mp3')
            );
            Future.delayed(Duration(seconds: 1),()async{
              await showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [

                      Image.asset("assets/image/player1Wins (1).jpg"),

                      Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ElevatedButton(
                            onPressed: () async{
                              await player.play(
                                  AssetSource('sound/play.mp3')
                              );
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => GameScreen(isComputer: widget.isComputer,)),
                              );
                            },

                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                elevation: 10, // shadow depth
                                // shadowColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)
                                )
                            ),


                            child: const Text("Restart",
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18),
                            ),
                          )
                      )
                    ],
                  );
                },
              );
            });

          }

        }

        else if(Player2Amount<list_of_object[1+blueCurrentTile*7]&&blueRentCalculation[blueCurrentTile]==0){
        }
        else {
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) {

              if (widget.isComputer == true) {
                Future.delayed(const Duration(milliseconds: 800), ()async {
                  if (Navigator.canPop(context)&&blueRentCalculation[blueCurrentTile]==0) {
                    Player2Amount -= list_of_object[1 + blueCurrentTile * 7];
                    blueRentCalculation[blueCurrentTile] = 1;
                    bluePurchase.add(Offset(leftBluePosition, topBluePosition));
                    await player.play(
                        AssetSource('sound/stamp.mp3')
                    );

                    Navigator.pop(context);

                    setState(() {});
                  }

                  else{
                    Navigator.pop(context);
                  }

                });
              }
              return RotatedBox(
                quarterTurns: 2,
                child: Align(
                  alignment: Alignment.center,
                  child: Dialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    backgroundColor: Colors.yellow.shade200,
                    insetPadding: EdgeInsets.symmetric(horizontal: 90),
                    child: Container(
                      padding: EdgeInsets.all(16),
                      height: 280,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            list_of_object[0 + blueCurrentTile * 7].toString(),
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 10),
                          Text("Buy:\$" +
                              list_of_object[1 + blueCurrentTile * 7].toString(),
                            style: TextStyle(fontWeight: FontWeight.bold),),
                          Text("Rent:",
                            style: TextStyle(fontWeight: FontWeight.bold),),
                          Text("    1.\$" + list_of_object[2 + blueCurrentTile * 7]
                              .toString() +
                              "\n    2.\$" + list_of_object[3 + blueCurrentTile * 7]
                              .toString() +
                              "\n    3.\$" + list_of_object[4 + blueCurrentTile * 7]
                              .toString() +
                              "\n    4.\$" +
                              list_of_object[5 + blueCurrentTile * 7].toString()
                          ),
                          Text("Sell: \$" +
                              list_of_object[6 + blueCurrentTile * 7].toString(),
                            style: TextStyle(fontWeight: FontWeight.bold),),
                          SizedBox(height: 20),
                          Row(
                            children: [

                              Spacer(),

                              ElevatedButton(
                                onPressed: () async{
                                  if (blueRentCalculation[blueCurrentTile]>0) {
                                    Player2Amount = Player2Amount +
                                        list_of_object[6 + blueCurrentTile * 7];
                                    blueRentCalculation[blueCurrentTile]=0;
                                    bluePurchase.remove(Offset(leftBluePosition, topBluePosition));

                                  }
                                  else {
                                    await player.play(
                                        AssetSource('sound/stamp.mp3')
                                    );
                                    Player2Amount = Player2Amount -
                                        list_of_object[1 + blueCurrentTile * 7];
                                    blueRentCalculation[blueCurrentTile]=1;
                                    bluePurchase.add(Offset(leftBluePosition, topBluePosition));

                                  }

                                  Navigator.pop(context);
                                  setState(()

                                  {
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.black,
                                    shadowColor: Colors.black,
                                    splashFactory:InkSplash.splashFactory
                                ),
                                child: Text(
                                    BuySellBlue()
                                ),
                              ),

                              Spacer(),
                              Spacer(),

                              ElevatedButton(
                                onPressed: () async{
                                  await player.play(
                                      AssetSource('sound/skip.mp3')
                                  );
                                  Navigator.pop(context);
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.black,
                                    shadowColor: Colors.black,
                                    splashFactory:InkSplash.splashFactory
                                ),
                                child: Text("Skip"),
                              ),

                              Spacer()
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              );



            },
          );
        }

        break;

    }

    isMoving = false;

    setState(() {
      player_1_playing = true;
    });
  }


  @override
  Widget build(BuildContext context) {

    double h = MediaQuery.of(context).size.height;
    double w = MediaQuery.of(context).size.width;


    return WillPopScope(
      onWillPop: () async {
        bool exit = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Exit Game"),
            content: Text("Are you sure you want to exit?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text("No"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text("Yes"),
              ),
            ],
          ),
        );

        return exit; // true = exit, false = stay
      },
      child: Scaffold(
        body: Container(
          color: Colors.yellow.shade300,
          child: Stack(
            children: [
              Column(
                children: [
                  Spacer(),
                  Container(
                    height: h*0.2,
                    width: h*0.33,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(21)),
                        color: Colors.blueGrey,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.5),
                              blurRadius: 15,
                              offset: Offset(0, 6),
                            )
                          ],

                    ),
                    child: Column(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            children: [
                              Spacer(),
                              Expanded(
                                flex: 3,
                                child:Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(14)
                                      ),
                                      clipBehavior: Clip.hardEdge,
                                      width: w*0.14,
                                      child: IgnorePointer(
                                        ignoring: player_1_playing,
                                        child: DiceWebView(
                                          key: diceKey,
                                          onDiceRolled: (value) async {
                                            context.read<DiceProvider>().setDiceValue(value);

                                            await Future.delayed(const Duration(seconds: 1));

                                            await moveBlueToken(path);


                                          },
                                        )
                                      ),
                                    ),


                                    if(!player_1_playing)
                                      Positioned(
                                        left: -7,
                                        child: SlideTransition(
                                          position: leftArrowAnim,
                                          child: const Icon(
                                            Icons.arrow_right,
                                            color: Colors.deepPurple,
                                            size: 30,
                                          ),
                                        ),
                                      ),


                                    if(!player_1_playing)
                                      Positioned(
                                        right: -7,
                                        child: SlideTransition(
                                          position: rightArrowAnim,
                                          child: const Icon(
                                            Icons.arrow_left,
                                            color: Colors.deepPurple,
                                            size: 30,
                                          ),
                                        ),
                                      ),


                                  ],
                                ),
                              ),
                              Spacer(),
                              Expanded(
                                flex:2,
                                child: RotatedBox(
                                  quarterTurns: 2,
                                  child: Text(
                                    "Amount:\$"+Player2Amount.toString(),
                                    style: TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),

                            ],
                          ),
                        ),
                        SizedBox(
                          height: h*0.005,
                        ),
                        Expanded(
                          flex:1,
                          child: Container(
                            width: w*0.73,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(Radius.circular(17)),
                                color: Colors.blue
                            ),
                            child: Row(
                              children: [
                                // SizedBox(width: w*0.02,),
                                CircleAvatar(
                                  backgroundColor: Colors.white,
                                  child: RotatedBox(
                                    quarterTurns: 2,
                                    child: Image.asset("assets/image/generated-image-1-removebg-preview.png",),

                                  ),

                                ),
                                Expanded(
                                  flex: 2,
                                  child: RotatedBox(
                                      quarterTurns: 2,
                                      child: Center(child: Text(
                                        widget.isComputer ? "Computer" : "Player-2",
                                        style: TextStyle(
                                            color: Colors.yellow.shade500,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20
                                        ),
                                      )
                                      )
                                  ),
                                ),
                                CircleAvatar(
                                  child: RotatedBox(
                                      quarterTurns: 2,
                                      child: Image.asset("assets/image/aquaAeroplane-removebg-preview (1).png")),
                                  backgroundColor: Colors.white,
                                ),

                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: h*0.005,
                        ),

                      ],
                    ),
                  ),
                  Spacer(),

                  Center(
                    child: AspectRatio(
                      aspectRatio: 1, // keeps board square
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: LayoutBuilder(
                          builder: (context, constraints) {

                            boardW = constraints.maxWidth;
                            boardH = constraints.maxHeight;

                            if (!initialPositionSet) {
                              topPosition = boardH * 0.825;
                              leftPosition = boardW * 0.025;

                              topBluePosition = boardH * 0.025;
                              leftBluePosition = boardW * 0.825;

                              initialPositionSet = true;
                            }

                            path = [

                              Offset(boardW*0.025, boardH*0.825),
                              Offset(boardW*0.025, boardH*0.665),
                              Offset(boardW*0.025, boardH*0.545),
                              Offset(boardW*0.025, boardH*0.425),
                              Offset(boardW*0.025, boardH*0.305),
                              Offset(boardW*0.025, boardH*0.185),

                              Offset(boardW*0.025, boardH*0.025),
                              Offset(boardW*0.185, boardH*0.025),
                              Offset(boardW*0.305, boardH*0.025),
                              Offset(boardW*0.425, boardH*0.025),
                              Offset(boardW*0.545, boardH*0.025),
                              Offset(boardW*0.665, boardH*0.025),
                              Offset(boardW*0.825, boardH*0.025),

                              Offset(boardW*0.825, boardH*0.185),
                              Offset(boardW*0.825, boardH*0.305),
                              Offset(boardW*0.825, boardH*0.425),
                              Offset(boardW*0.825, boardH*0.545),
                              Offset(boardW*0.825, boardH*0.665),
                              Offset(boardW*0.825, boardH*0.825),

                              Offset(boardW*0.665, boardH*0.825),
                              Offset(boardW*0.545, boardH*0.825),
                              Offset(boardW*0.425, boardH*0.825),
                              Offset(boardW*0.305, boardH*0.825),
                              Offset(boardW*0.185, boardH*0.825),


                            ];

                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.orange.shade200,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.5),
                                    blurRadius: 25,
                                    offset: Offset(0, 6),
                                  )
                                ],
                              ),

                              child: Stack(
                                children: [

                                  Column(
                                    children: [
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          color: Colors.blue,
                                          child: Row(
                                            children: [
                                              Expanded(
                                                  flex: 1,
                                                  child: Image.asset("assets/image/guess.png",
                                                    fit: BoxFit.fill,
                                                    width: double.infinity,
                                                    height: double.infinity,
                                                  )
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Container(
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                          flex:1,
                                                          child:Column(
                                                            children: [
                                                              Expanded(flex: 2,
                                                                  child: FittedBox(
                                                                    child: Text("Russia",
                                                                      style: TextStyle(fontWeight: FontWeight.bold),
                                                                    ),
                                                                  )
                                                              ),
                                                              Expanded(child: Image.asset(
                                                                "assets/image/Russia.jpeg",
                                                                fit: BoxFit.fill,
                                                                width: double.infinity,
                                                                height: double.infinity,
                                                              ),
                                                                flex: 6,),
                                                              Expanded(
                                                                  flex: 2,
                                                                  child: FittedBox(
                                                                    child: Text("\$2500",
                                                                        style: TextStyle(fontWeight: FontWeight.bold)
                                                                    ),
                                                                  )
                                                              )
                                                            ],
                                                          )
                                                      ),
                                                      Expanded(
                                                        child: Image.asset(
                                                          "assets/image/500r2.jpg",
                                                          fit: BoxFit.fill,
                                                          width: double.infinity,
                                                          height: double.infinity,
                                                        ),
                                                        flex: 1,
                                                      ),
                                                      Expanded(
                                                        child: Column(
                                                          children: [
                                                            Expanded(flex: 2,
                                                                child: FittedBox(
                                                                  child: Text("China",
                                                                      style: TextStyle(fontWeight: FontWeight.bold)
                                                                  ),
                                                                )
                                                            ),
                                                            Expanded(child: Image.asset(
                                                              "assets/image/China.jpeg",
                                                              fit: BoxFit.fill,
                                                              width: double.infinity,
                                                              height: double.infinity,
                                                            ),flex: 6,),
                                                            Expanded(
                                                                flex: 2,
                                                                child: FittedBox(
                                                                  child: Text("\$2150",
                                                                      style: TextStyle(fontWeight: FontWeight.bold)
                                                                  ),
                                                                )
                                                            )
                                                          ],
                                                        ),
                                                        flex: 1,
                                                      ),
                                                      Expanded(
                                                        child:RotatedBox(
                                                          quarterTurns: 2,
                                                          child: Image.asset("assets/image/1000r2.jpg",
                                                            fit: BoxFit.fill,
                                                            width: double.infinity,
                                                            height: double.infinity,
                                                          ),
                                                        ),
                                                        flex: 1,
                                                      ),Expanded(
                                                        child: Column(
                                                          children: [
                                                            Expanded(flex: 2,
                                                                child: FittedBox(
                                                                  child: Text("Japan",
                                                                      style: TextStyle(fontWeight: FontWeight.bold)
                                                                  ),
                                                                )
                                                            ),
                                                            Expanded(child: Image.asset(
                                                              "assets/image/Japan.jpeg",
                                                              fit: BoxFit.fill,
                                                              width: double.infinity,
                                                              height: double.infinity,
                                                            ),flex: 6,),
                                                            Expanded(
                                                                flex: 2,
                                                                child: FittedBox(
                                                                  child: Text("\$1800",
                                                                      style: TextStyle(fontWeight: FontWeight.bold)
                                                                  ),
                                                                )
                                                            )
                                                          ],
                                                        ),
                                                        flex: 1,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                  flex: 1,
                                                  child: Stack(
                                                      children:[
                                                        Image.asset("assets/image/blueArrow.png",
                                                          fit: BoxFit.fill,
                                                          width: double.infinity,
                                                          height: double.infinity,

                                                        ),
                                                      ]
                                                  )
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 3,
                                        child: Container(
                                          child: Row(
                                            children: [
                                              Expanded(
                                                flex: 1,
                                                child: Container(
                                                  child: Column(
                                                    children: [
                                                      Expanded(
                                                        child: Row(
                                                          children: [
                                                            Expanded(
                                                                flex: 2,
                                                                child:RotatedBox(quarterTurns: 3,
                                                                  child:FittedBox(child: Text("Iran",style: TextStyle(fontWeight: FontWeight.bold),)),
                                                                )
                                                            ),
                                                            Expanded(
                                                              child: Image.asset(
                                                                "assets/image/Iran.jpeg",
                                                                fit: BoxFit.fill,
                                                                width: double.infinity,
                                                                height: double.infinity,
                                                              ),flex: 6,),
                                                            Expanded(
                                                                flex: 2,
                                                                child: RotatedBox(
                                                                    quarterTurns: 3,
                                                                    child: FittedBox(
                                                                        child: Text("\$3200",style: TextStyle(fontWeight: FontWeight.bold),))
                                                                )
                                                            )
                                                          ],
                                                        ),
                                                        flex: 1,
                                                      ),
                                                      Expanded(
                                                        child: Row(
                                                          children: [
                                                            Expanded(
                                                                flex: 2,
                                                                child:RotatedBox(quarterTurns: 3,
                                                                  child:FittedBox(child: Text("Pakistan",style: TextStyle(fontWeight: FontWeight.bold),)),
                                                                )
                                                            ),
                                                            Expanded(
                                                              child: Image.asset(
                                                                "assets/image/pakistan.jpeg",
                                                                fit: BoxFit.fill,
                                                                width: double.infinity,
                                                                height: double.infinity,
                                                              ),flex: 6,),
                                                            Expanded(
                                                                flex: 2,
                                                                child: RotatedBox(
                                                                    quarterTurns: 3,
                                                                    child: FittedBox(
                                                                        child: Text("\$2100",style: TextStyle(fontWeight: FontWeight.bold),))
                                                                )
                                                            )
                                                          ],
                                                        ),
                                                        flex: 1,
                                                      ),
                                                      Expanded(
                                                        child: RotatedBox(
                                                          quarterTurns: 1,
                                                          child: Image.asset(
                                                            "assets/image/1000r2.jpg",
                                                            fit: BoxFit.fill,
                                                            width: double.infinity,
                                                            height: double.infinity,
                                                          ),
                                                        ),
                                                        flex: 1,
                                                      ),Expanded(
                                                        child: Row(
                                                          children: [
                                                            Expanded(
                                                                flex: 2,
                                                                child:RotatedBox(quarterTurns: 3,
                                                                  child:FittedBox(child: Text("Nepal",style: TextStyle(fontWeight: FontWeight.bold),)),
                                                                )
                                                            ),
                                                            Expanded(
                                                              child: Image.asset(
                                                                "assets/image/Nepal.jpeg",
                                                                fit: BoxFit.fill,
                                                                width: double.infinity,
                                                                height: double.infinity,
                                                              ),flex: 6,),
                                                            Expanded(
                                                                flex: 2,
                                                                child: RotatedBox(
                                                                    quarterTurns: 3,
                                                                    child: FittedBox(
                                                                        child: Text("\$3750",style: TextStyle(fontWeight: FontWeight.bold),))
                                                                )
                                                            )
                                                          ],
                                                        ),
                                                        flex: 1,
                                                      ),Expanded(
                                                        child: Row(
                                                          children: [
                                                            Expanded(
                                                                flex: 2,
                                                                child:RotatedBox(quarterTurns: 3,
                                                                  child:FittedBox(child: Text("India",style: TextStyle(fontWeight: FontWeight.bold),)),
                                                                )
                                                            ),
                                                            Expanded(
                                                              child: Image.asset(
                                                                "assets/image/India.jpeg",
                                                                fit: BoxFit.fill,
                                                                width: double.infinity,
                                                                height: double.infinity,
                                                              ),flex: 6,),
                                                            Expanded(
                                                                flex: 2,
                                                                child: RotatedBox(
                                                                    quarterTurns: 3,
                                                                    child: FittedBox(
                                                                        child: Text("\$3050",style: TextStyle(fontWeight: FontWeight.bold),))
                                                                )
                                                            )
                                                          ],
                                                        ),
                                                        flex: 1,
                                                      ),

                                                    ],
                                                  ),
                                                ),

                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Stack(
                                                  children: [
                                                    Image.asset(
                                                      "assets/image/logoNBG.jpg",
                                                      fit: BoxFit.fill,
                                                      width: double.infinity,
                                                      height: double.infinity,
                                                    ),


                                                    if (tempImage != null)
                                                      RotatedBox(
                                                        quarterTurns: player_1_playing ? 2 : 0,
                                                        child: Center(
                                                          child: Image.asset(
                                                            tempImage!,
                                                            width: 200,
                                                          ),
                                                        ),
                                                      ),

                                                  ],
                                                ),
                                              ),

                                              Expanded(
                                                flex: 1,
                                                child: Container(
                                                  child: Column(
                                                    children: [
                                                      Expanded(
                                                        child:Stack(
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  Expanded(
                                                                      flex: 2,
                                                                      child:RotatedBox(quarterTurns: 1,
                                                                        child:FittedBox(child: Text("\$2500",style: TextStyle(fontWeight: FontWeight.bold),)),
                                                                      )
                                                                  ),
                                                                  Expanded(
                                                                    child: Image.asset(
                                                                      "assets/image/Thailand.jpeg",
                                                                      fit: BoxFit.fill,
                                                                      width: double.infinity,
                                                                      height: double.infinity,
                                                                    ),flex: 6,),
                                                                  Expanded(
                                                                      flex: 2,
                                                                      child: RotatedBox(
                                                                          quarterTurns: 1,
                                                                          child: FittedBox(
                                                                              child: Text("Thailand",style: TextStyle(fontWeight: FontWeight.bold),))
                                                                      )
                                                                  )
                                                                ],
                                                              ),
                                                            ]
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Image.asset(
                                                          "assets/image/500r.jpg",
                                                          fit: BoxFit.fill,
                                                          width: double.infinity,
                                                          height: double.infinity,
                                                        ),
                                                        flex: 1,
                                                      ),
                                                      Expanded(
                                                        child: Row(
                                                          children: [
                                                            Expanded(
                                                                flex: 2,
                                                                child:RotatedBox(quarterTurns: 1,
                                                                  child:FittedBox(child: Text("\$2025",style: TextStyle(fontWeight: FontWeight.bold),)),
                                                                )
                                                            ),
                                                            Expanded(
                                                              child: Image.asset(
                                                                "assets/image/Australia.jpeg",
                                                                fit: BoxFit.fill,
                                                                width: double.infinity,
                                                                height: double.infinity,
                                                              ),flex: 6,),
                                                            Expanded(
                                                                flex: 2,
                                                                child: RotatedBox(
                                                                    quarterTurns: 1,
                                                                    child: FittedBox(
                                                                        child: Text("Australia",style: TextStyle(fontWeight: FontWeight.bold),))
                                                                )
                                                            )
                                                          ],
                                                        ),
                                                        flex: 1,
                                                      ),Expanded(
                                                        child: RotatedBox(
                                                          quarterTurns: 1,
                                                          child: Image.asset(
                                                            "assets/image/1000r2.jpg",
                                                            fit: BoxFit.fill,
                                                            width: double.infinity,
                                                            height: double.infinity,
                                                          ),
                                                        ),
                                                        flex: 1,
                                                      ),Expanded(
                                                        child: Row(
                                                          children: [
                                                            Expanded(
                                                                flex: 2,
                                                                child:RotatedBox(quarterTurns: 1,
                                                                  child:FittedBox(child: Text("\$1750",style: TextStyle(fontWeight: FontWeight.bold),)),
                                                                )
                                                            ),
                                                            Expanded(
                                                              child: Image.asset(
                                                                "assets/image/France.jpeg",
                                                                fit: BoxFit.fill,
                                                                width: double.infinity,
                                                                height: double.infinity,
                                                              ),flex: 6,),
                                                            Expanded(
                                                                flex: 2,
                                                                child: RotatedBox(
                                                                    quarterTurns: 1,
                                                                    child: FittedBox(
                                                                        child: Text("France",style: TextStyle(fontWeight: FontWeight.bold),))
                                                                )
                                                            )
                                                          ],
                                                        ),
                                                        flex: 1,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          color: Colors.green,
                                          child: Row(
                                            children: [
                                              Expanded(
                                                  flex: 1,
                                                  child: Image.asset("assets/image/greenArrow.png",
                                                    fit: BoxFit.fill,
                                                    width: double.infinity,
                                                    height: double.infinity,
                                                  )
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Container(
                                                  color: Colors.pink,
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        child: RotatedBox(
                                                          quarterTurns: 2,
                                                          child: Column(
                                                            children: [
                                                              Expanded(
                                                                  flex: 2,
                                                                  child:FittedBox(child: Text("Brazil",style: TextStyle(fontWeight: FontWeight.bold),))
                                                              ),
                                                              Expanded(
                                                                child: Image.asset(
                                                                  "assets/image/Brazil.jpeg",
                                                                  fit: BoxFit.fill,
                                                                  width: double.infinity,
                                                                  height: double.infinity,
                                                                ),flex: 6,),
                                                              Expanded(
                                                                  flex: 2,
                                                                  child: FittedBox(
                                                                      child: Text("\$2500",style: TextStyle(fontWeight: FontWeight.bold),))
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                        flex: 1,
                                                      ),
                                                      Expanded(
                                                        child: RotatedBox(
                                                          quarterTurns: 2,
                                                          child: Column(
                                                            children: [
                                                              Expanded(
                                                                  flex: 2,
                                                                  child:FittedBox(child: Text("US",style: TextStyle(fontWeight: FontWeight.bold),))
                                                              ),
                                                              Expanded(
                                                                child: Image.asset(
                                                                  "assets/image/US.jpeg",
                                                                  fit: BoxFit.fill,
                                                                  width: double.infinity,
                                                                  height: double.infinity,
                                                                ),flex: 6,),
                                                              Expanded(
                                                                  flex: 2,
                                                                  child: FittedBox(
                                                                      child: Text("\$4150",style: TextStyle(fontWeight: FontWeight.bold),))
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                        flex: 1,
                                                      ),
                                                      Expanded(
                                                        child: RotatedBox(
                                                          quarterTurns: 3,
                                                          child: Image.asset(
                                                            "assets/image/500r.jpg",
                                                            fit:BoxFit.fill,
                                                            width: double.infinity,
                                                            height: double.infinity,

                                                          ),
                                                        ),
                                                        flex: 1,
                                                      ),Expanded(
                                                        child: RotatedBox(
                                                          quarterTurns: 2,
                                                          child: Column(
                                                            children: [
                                                              Expanded(
                                                                  flex: 2,
                                                                  child:FittedBox(child: Text("London",style: TextStyle(fontWeight: FontWeight.bold),))
                                                              ),
                                                              Expanded(
                                                                child: Image.asset(
                                                                  "assets/image/London.jpeg",
                                                                  fit: BoxFit.fill,
                                                                  width: double.infinity,
                                                                  height: double.infinity,
                                                                ),flex: 6,),
                                                              Expanded(
                                                                  flex: 2,
                                                                  child: FittedBox(
                                                                      child: Text("\$3500",style: TextStyle(fontWeight: FontWeight.bold),))
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                        flex: 1,
                                                      ),Expanded(
                                                        child: RotatedBox(
                                                          quarterTurns: 2,
                                                          child: Column(
                                                            children: [
                                                              Expanded(
                                                                  flex: 2,
                                                                  child:FittedBox(child: Text("Italy",style: TextStyle(fontWeight: FontWeight.bold),))
                                                              ),
                                                              Expanded(
                                                                child: Image.asset(
                                                                  "assets/image/Italy.jpeg",
                                                                  fit: BoxFit.fill,
                                                                  width: double.infinity,
                                                                  height: double.infinity,
                                                                ),flex: 6,),
                                                              Expanded(
                                                                  flex: 2,
                                                                  child: FittedBox(
                                                                      child: Text("\$4500",style: TextStyle(fontWeight: FontWeight.bold),))
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                      )
                                                    ],

                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                  flex: 1,
                                                  child: Image.asset("assets/image/pilot.jpeg",
                                                    fit: BoxFit.fill,
                                                    width: double.infinity,
                                                    height: double.infinity,
                                                  )
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                    ],
                                  ),

                                  // Board background
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.black, width: 2),
                                    ),
                                  ),

                                  Stack(
                                    children: greenPurchase.map((pos){
                                      return Positioned(
                                        left: pos.dx,
                                        top: pos.dy,
                                        child: Image.asset(
                                          "assets/image/greenStamp-removebg-preview.png",
                                          width: boardW*0.15,
                                        ),
                                      );
                                    }).toList(),
                                  ),

                                  Stack(
                                    children: bluePurchase.map((pos){
                                      return Positioned(
                                        left: pos.dx,
                                        top: pos.dy+boardW*0.02,
                                        child: RotatedBox(
                                          quarterTurns: 2,
                                          child: Image.asset(
                                            "assets/image/generated-image-1-removebg-preview.png",
                                            width: boardW*0.15,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),

                                  // Airplane
                                  AnimatedPositioned(
                                    duration: const Duration(milliseconds: 250),
                                    top: topPosition,
                                    left: leftPosition,
                                    child: RotatedBox(
                                      quarterTurns: rotate,
                                      child: Image.asset(
                                        'assets/image/greenAeroplane-removebg-preview.png',
                                        width: boardW * 0.15,
                                      ),
                                    ),
                                  ),

                                  AnimatedPositioned(
                                    duration: const Duration(milliseconds: 250),
                                    top: topBluePosition,
                                    left: leftBluePosition,
                                    child: RotatedBox(
                                      quarterTurns: blueAeroplanerotate,
                                      child: Image.asset(
                                        'assets/image/aquaAeroplane-removebg-preview (1).png',
                                        width: boardW * 0.15,
                                      ),
                                    ),
                                  ),

                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  Spacer(),

                  Container(
                    height: h*0.2,
                    width: h*0.33,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(21)),
                        color: Colors.greenAccent.shade100,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 25,
                          offset: Offset(0, 6),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: h*0.005,
                        ),
                        Expanded(
                          flex:1,
                          child: Container(
                            width: w*0.73,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(Radius.circular(17)),
                                color: Colors.green
                            ),
                            child: Row(
                              children: [
                                // SizedBox(width: w*0.02,),
                                CircleAvatar(
                                  child: Image.asset("assets/image/greenAeroplane-removebg-preview.png",),
                                  backgroundColor: Colors.white,

                                ),

                                Expanded(
                                  flex: 2,
                                  child: Center(
                                    child: Text("Player-1",
                                      style: TextStyle(
                                          color: Colors.yellow.shade500,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,

                                      ),
                                    ),
                                  ),
                                ),
                                CircleAvatar(
                                  child: Image.asset("assets/image/greenStamp-removebg-preview.png"),
                                  backgroundColor: Colors.white,
                                )
                              ],
                            ),
                          ),
                        ),
                        // SizedBox(
                        //   height: h*0.005,
                        // ),
                        Expanded(
                          flex: 3,
                          child: Column(
                            children: [
                              Expanded(
                                flex:2,
                                child: Text(
                                  "Amount:\$"+Player1Amount.toString(),
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Spacer(),
                              Expanded(
                                flex: 3,
                                child:Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14)
                                    ),
                                    clipBehavior: Clip.hardEdge,
                                    width: w*0.14,
                                    child: IgnorePointer(
                                      ignoring: !player_1_playing,
                                      child: DiceWebView(
                                        // key: diceKey,
                                        onDiceRolled: (value) async{


                                          context.read<DiceProvider>().setDiceValue(value);

                                          await Future.delayed(Duration(milliseconds: 800));

                                          await moveToken(path);


                                        },
                                      ),
                                    ),
                                  ),

                                    if(player_1_playing)
                                      Positioned(
                                        left: -7,
                                        child: SlideTransition(
                                          position: leftArrowAnim,
                                          child: const Icon(
                                            Icons.arrow_right,
                                            color: Colors.deepPurple,
                                            size: 30,
                                          ),
                                        ),
                                      ),


                                    if(player_1_playing)
                                      Positioned(
                                        right: -7,
                                        child: SlideTransition(
                                          position: rightArrowAnim,
                                          child: const Icon(
                                            Icons.arrow_left,
                                            color: Colors.deepPurple,
                                            size: 30,
                                          ),
                                        ),
                                      ),

                                  ],
                                ),
                              ),
                              Spacer(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Spacer()
                ],
              ),

              Positioned(
                top: h*0.22,
                right: 10,
                child: GestureDetector(
                  onTap: () {
                    showPauseMenu(context);
                  },
                  child: Container(
                    padding: EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.pause, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
