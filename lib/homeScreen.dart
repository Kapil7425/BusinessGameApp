import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:new_business_game/main.dart';

class Homescreen extends StatelessWidget{
  @override
  Widget build(BuildContext context) {

    double h = MediaQuery.of(context).size.height;
    double w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(

        child: Container(
          width: w*0.8,
          height: h*0.5,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.black,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.5),
                blurRadius: 35,
                offset: Offset(0, 6),
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Spacer(),

              Text("Welcome to",style: TextStyle(
                color: Colors.yellow.shade500,
                fontSize: 40,
                fontWeight: FontWeight.bold
              ),),

              Spacer(),

              Center(
                    child: Container(
                      width: w*0.3,
                      height: h*0.08,
                      child: Image.asset("assets/image/nbg.png",fit: BoxFit.fill,),
                    ),
              ),



              Text("(New Bussiness Game)",style: TextStyle(
                color: Colors.yellow.shade500,
                fontSize: 20,
                fontWeight: FontWeight.bold
              ),),

              Spacer(),

              ElevatedButton(onPressed: ()async{

                await AudioPlayer().play(
                    AssetSource('sound/play.mp3')
                );

                Navigator.pushReplacement(context,
                    MaterialPageRoute(
                      builder: (context) => GameScreen(isComputer: true,),
                    )
                );


              }, child: Text("PlayVSComputer"),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow,
                    foregroundColor: Colors.black,
                    elevation: 10, // shadow depth
                    shadowColor: Colors.black,
                    splashFactory:InkRipple.splashFactory,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)
                    ),
                  fixedSize: Size(w*0.6, h*0.01),
                ),
              ),

              Spacer(),

              ElevatedButton(onPressed: ()async{

                await AudioPlayer().play(
                    AssetSource('sound/play.mp3')
                );

                Navigator.pushReplacement(context,
                    MaterialPageRoute(
                      builder: (context) => GameScreen(),
                    )
                );


              }, child: Text("Play Multiplayer"),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow,
                    foregroundColor: Colors.black,
                    elevation: 10, // shadow depth
                    shadowColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)
                    ),
                  fixedSize: Size(w*0.6, h*0.01),
                ),
              ),



              Spacer()
            ],
          ),
        ),

      ),
    );
  }
}