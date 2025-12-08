import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:trackeasier/screens/home/views/main_screen.dart';

import '../../../app_view.dart';
import '../../home/views/home_screen.dart';

class AddExpense extends StatefulWidget {
  const AddExpense({super.key});

  @override
  State<AddExpense> createState() => _AddExpenseState();
}

class _AddExpenseState extends State<AddExpense> {

  TextEditingController expenseController = TextEditingController();
  TextEditingController categoryController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  DateTime selectDate = DateTime.now();

  final List<Map<String, dynamic>> menuItems = [
    {'label': 'Petrol', 'icon': const AssetImage('assets/petrol.png')},
    {'label': 'Other',  'icon': const AssetImage('assets/arrow.png')},
    {'label': 'Food',   'icon': const AssetImage('assets/dish.png')},
    {'label': 'Medical',   'icon': const AssetImage('assets/hospital.png')},
  ];

  AssetImage? selectedIcon;
  void _openCategoryPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return ListView(
          children: menuItems.map((item) {
            return ListTile(
              leading: Image(image: item['icon'], height: 24, width: 24),
              title: Text(item['label']),
              onTap: () {
                setState(() {
                  categoryController.text = item['label'];
                  selectedIcon = item['icon'];
                });
                Navigator.pop(context);
              },
            );
          }).toList(),
        );
      },
    );
  }
  @override
  void initState() {
    // TODO: implement initState
    dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:()=> FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.background,
        ),
        body:Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Add Expenses",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,

                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.7,
                child: TextFormField(
                  controller:expenseController,
                  keyboardType: TextInputType.number ,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  textAlignVertical: TextAlignVertical.center,
                  decoration: InputDecoration(
                    border:  OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon:
                    Icon(Icons.currency_rupee_rounded,size:16,color:Colors.grey),

                  ),
                ),
              ),
              SizedBox(height: 18,),
              TextFormField(
                controller:categoryController,
                textAlignVertical: TextAlignVertical.center,
                readOnly: true,
                onTap: _openCategoryPicker,
                decoration: InputDecoration(
                  hintText: "Category",
                  border:  OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: selectedIcon == null
                      ? const Icon(Icons.list, size: 16, color: Colors.grey)
                      : Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Image(image: selectedIcon!, width: 20, height: 20),
                  ),

                  suffixIcon:
                  Icon(Icons.arrow_drop_down,size: 16,color:Colors.grey),


                ),
              ),
              SizedBox(height: 16,),
              TextFormField(
                controller:dateController,
                textAlignVertical: TextAlignVertical.center,
                readOnly: true,
                onTap: () async {
                  DateTime? newDate = await showDatePicker(
                      context: context,
                      initialDate: selectDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(Duration(days:365))
                  );

                  if(newDate != null){
                    setState(() {
                      dateController.text = DateFormat('dd/MM/yyyy').format(newDate);
                      selectDate = newDate;
                    });
                  }
                },
                decoration: InputDecoration(
                  hintText: "Date",
                  border:  OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon:
                  Icon(Icons.date_range_outlined,size:16,color:Colors.grey),
                ),
              ),
              SizedBox(height: 32,),
              SizedBox(
                width: double.infinity,
                  height: kToolbarHeight,
                  child: TextButton(onPressed: saveData,
                    style:
                  TextButton.styleFrom(backgroundColor: Colors.black,shape:RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child:Text("Save..",style: TextStyle(
                      fontSize: 22,color:Colors.white
                    ),),)
              )
            ],
          ),
        )
      ),
    );
  }
  void saveData() async {
    String expense = expenseController.text.trim();
    String category = categoryController.text.trim();
    String date = dateController.text.trim();

    // Validate
    if (expense.isEmpty || category.isEmpty || date.isEmpty) {
      print("All fields required");
      return;
    }

    // Add to Firestore
    await FirebaseFirestore.instance.collection("budget").add({
      "expense": expense,
      "category": category,
      "date": date,
      "createdAt": Timestamp.now(),
    });

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen()),
    );


    print("Data saved successfully!");

    // Clear fields
    expenseController.clear();
    categoryController.clear();
    dateController.clear();
  }
}





