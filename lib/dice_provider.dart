import 'package:flutter/material.dart';

class DiceProvider extends ChangeNotifier {

  int _diceValue = 1;

  int get diceValue => _diceValue;

  void setDiceValue(int value){
    _diceValue = value;
    notifyListeners();
  }

}