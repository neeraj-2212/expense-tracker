import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class StatScreen extends StatefulWidget {
  const StatScreen({super.key});

  @override
  State<StatScreen> createState() => _StatScreenState();
}


class _StatScreenState extends State<StatScreen> {

  String selectedDay = "";
  List<String> days = [];


  String selectedFilter = "Monthly"; // Monthly or Yearly

  String selectedMonth = "";
  String selectedYear = "";

  final List<String> months = [
    "January","February","March","April","May","June",
    "July","August","September","October","November","December"
  ];

  final List<String> years = [
    "2023","2024","2025","2026"
  ];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    DateTime now = DateTime.now();

    selectedMonth = months[now.month - 1];   // current month
    selectedYear = now.year.toString();
    selectedDay = now.day.toString();   // Today

    generateDaysForMonth(now.year, now.month);
  }

  void generateDaysForMonth(int year, int month) {
    int count = DateTime(year, month + 1, 0).day; // gives 28/29/30/31

    days = List.generate(count, (i) => (i + 1).toString());

    if (int.parse(selectedDay) > count) {
      selectedDay = "1";
    }
  }

  // Fetch category totals from Firestore
  Future<Map<String, double>> fetchCategoryTotals() async {
    DateTime now = DateTime.now();
    DateTime startDate;

    if (selectedFilter == "Monthly") {
      startDate = DateTime(now.year, now.month, 1);
    } else {
      startDate = DateTime(now.year, 1, 1);
    }

    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('budget')
        .get();

    Map<String, double> totals = {};

    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;

      // Parse date from Firestore (string format: "08/12/2025")
      String dateString = data['date'];
      DateTime dt = DateTime.parse(
          "${dateString.substring(6)}-${dateString.substring(3,5)}-${dateString.substring(0,2)}"
      );

      // Matching filters
      bool monthMatch = dt.month == (months.indexOf(selectedMonth) + 1);
      bool yearMatch = dt.year.toString() == selectedYear;
      bool dayMatch = dt.day.toString() == selectedDay;



      if (!monthMatch || !yearMatch || !dayMatch) continue;

      String category = data['category'];
      double amount = double.parse(data['expense'].toString());

      totals[category] = totals.containsKey(category)
          ? totals[category]! + amount
          : amount;
    }


    return totals;
  }

  // Convert totals to PieChart sections
  List<PieChartSectionData> getPieSections(Map<String, double> data) {
    final colors = [
      Colors.purple,
      Colors.green,
      Colors.yellow,
      Colors.orange,
      Colors.blue,
      Colors.red
    ];

    int index = 0;

    return data.entries.map((entry) {
      final section = PieChartSectionData(
        title: entry.key,
        value: entry.value,
        color: colors[index % colors.length],
        radius: 60,
        titleStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      );
      index++;
      return section;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              "Statistics",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 20),

            // Filter: Monthly / Yearly
            Row(
              children: [
                ChoiceChip(
                  label: Text("Monthly"),
                  selected: selectedFilter == "Monthly",
                  onSelected: (_) {
                    setState(() => selectedFilter = "Monthly");
                  },
                ),
                SizedBox(width: 10),
                ChoiceChip(
                  label: Text("Yearly"),
                  selected: selectedFilter == "Yearly",
                  onSelected: (_) {
                    setState(() => selectedFilter = "Yearly");
                  },
                ),
              ],
            ),

            SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // MONTH DROPDOWN
                DropdownButton<String>(
                  value: selectedMonth,
                  items: months.map((m) {
                    return DropdownMenuItem(value: m, child: Text(m));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedMonth = value!;
                      generateDaysForMonth(int.parse(selectedYear), months.indexOf(selectedMonth) + 1);
                    });
                  },
                ),

                // YEAR DROPDOWN
                DropdownButton<String>(
                  value: selectedYear,
                  items: years.map((y) {
                    return DropdownMenuItem(value: y, child: Text(y));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedYear = value!;
                      generateDaysForMonth(int.parse(selectedYear), months.indexOf(selectedMonth) + 1);
                    });
                  },
                ),

                // Day Dropdown
                DropdownButton<String>(
                  value: selectedDay,
                  items: days.map((d) {
                    return DropdownMenuItem(value: d, child: Text(d));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedDay = value!;
                    });
                  },
                ),

              ],
            ),
            SizedBox(height: 15),


            // Firestore Data
            Expanded(
              child: FutureBuilder<Map<String, double>>(
                future: fetchCategoryTotals(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }

                  final totals = snapshot.data!;
                  final sections = getPieSections(totals);

                  double grandTotal =
                  totals.values.fold(0, (a, b) => a + b);

                  return Column(
                    children: [
                      // Pie Chart
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                        height: MediaQuery.of(context).size.width * 0.6,
                        child: PieChart(
                          PieChartData(
                            sections: sections,
                            centerSpaceRadius: 40,
                            sectionsSpace: 2,
                          ),
                        ),
                      ),

                      SizedBox(height: 20),

                      // Grand Total
                      Text(
                        "Total ${selectedFilter} Expense: ₹ ${grandTotal.toStringAsFixed(2)}",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                      SizedBox(height: 15),

                      // Category List
                      Expanded(
                        child: ListView(
                          children: totals.entries.map((entry) {
                            return ListTile(
                              leading: CircleAvatar(
                                child: Text(entry.key[0]),
                              ),
                              title: Text(entry.key),
                              trailing: Text(
                                "₹ ${entry.value.toStringAsFixed(2)}",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
