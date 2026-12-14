// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/screen/HOTO/HOTOQuestions/hoto_questions_screen.dart';
import '../../../../../widget/custom_text_t.dart';

class HotoScreen extends StatefulWidget {
  const HotoScreen({super.key});

  @override
  State<HotoScreen> createState() => _HotoScreenState();
}

class _HotoScreenState extends State<HotoScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String selectedFilter = 'All';
  final PageController _pageController = PageController(initialPage: 1000);
  int _currentPageIndex = 1000;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<DateTime> _getWeekDates(int pageIndex) {
    DateTime baseDate = DateTime.now();
    int weekOffset = pageIndex - 1000;
    DateTime weekStart = baseDate.add(Duration(days: weekOffset * 7));
    List<DateTime> weekDates = [];
    for (int i = 0; i < 7; i++) {
      weekDates.add(weekStart.add(Duration(days: i)));
    }
    return weekDates;
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).size.width * 0.04;
    List<DateTime> currentWeekDates = _getWeekDates(_currentPageIndex);
    String monthYear = DateFormat('MMMM yyyy').format(currentWeekDates[3]);

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back, color: ColorConstant.white),
        ),
        title: const TText(
          "HOTO",
          style: TextStyle(
            color: Colors.white,
            fontFamily: "Inter",
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(padding),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [ColorConstant.primary, ColorConstant.white],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 8),
                  // Calendar with Month/Year Header
                  Container(
                    decoration: BoxDecoration(
                      color: ColorConstant.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                    child: Column(
                      children: [
                        // Month and Year Header with Navigation
                        Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(),
                                onPressed: () {
                                  _pageController.previousPage(
                                    duration: Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                },
                                icon: Icon(Icons.chevron_left,
                                    color: ColorConstant.black, size: 20),
                              ),
                              TText(
                                monthYear,
                                style: TextStyle(
                                  fontFamily: "Inter",
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: ColorConstant.black,
                                ),
                              ),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(),
                                onPressed: () {
                                  _pageController.nextPage(
                                    duration: Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                },
                                icon: Icon(Icons.chevron_right,
                                    color: ColorConstant.black, size: 20),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 4),
                        // Horizontal Scrollable Week View
                        Container(
                          height: 65,
                          child: PageView.builder(
                            controller: _pageController,
                            onPageChanged: (index) {
                              setState(() {
                                _currentPageIndex = index;
                              });
                            },
                            itemBuilder: (context, pageIndex) {
                              List<DateTime> weekDates =
                                  _getWeekDates(pageIndex);
                              return Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: weekDates.map((day) {
                                  bool isSelected = _selectedDay != null &&
                                      day.day == _selectedDay!.day &&
                                      day.month == _selectedDay!.month &&
                                      day.year == _selectedDay!.year;
                                  bool isToday =
                                      day.day == DateTime.now().day &&
                                          day.month == DateTime.now().month &&
                                          day.year == DateTime.now().year;
                                  String dayName =
                                      DateFormat('EEE').format(day);
                                  bool isWeekend =
                                      day.weekday == DateTime.saturday ||
                                          day.weekday == DateTime.sunday;

                                  return Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedDay = day;
                                        });
                                      },
                                      child: Container(
                                        margin: EdgeInsets.symmetric(
                                            horizontal: 3, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? ColorConstant.primary
                                              : (isToday
                                                  ? ColorConstant.primary
                                                      .withValues(alpha: 0.1)
                                                  : ColorConstant.white),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: isSelected
                                                ? Colors.purple[900]!
                                                : Colors.grey
                                                    .withValues(alpha: 0.2),
                                            width: 1,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            TText(
                                              dayName,
                                              style: TextStyle(
                                                fontFamily: "Inter",
                                                fontSize: 10,
                                                fontWeight: FontWeight.w500,
                                                color: isSelected
                                                    ? ColorConstant.white
                                                    : (isWeekend
                                                        ? Colors.red[300]
                                                        : Colors.grey[600]),
                                              ),
                                            ),
                                            SizedBox(height: 2),
                                            TText(
                                              '${day.day}',
                                              style: TextStyle(
                                                fontFamily: "Inter",
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                color: isSelected
                                                    ? ColorConstant.white
                                                    : (isWeekend
                                                        ? Colors.red[300]
                                                        : ColorConstant.black),
                                              ),
                                            ),
                                            if (isToday && !isSelected)
                                              Container(
                                                margin: EdgeInsets.only(top: 2),
                                                width: 5,
                                                height: 5,
                                                decoration: BoxDecoration(
                                                  color: Colors.purple[900],
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12),
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: ColorConstant.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.search,
                            color: Colors.grey[600], size: 20),
                        hintText: 'Search',
                        hintStyle: TextStyle(
                          color: Colors.grey[600],
                          fontFamily: "Inter",
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  // Horizontal Scrollable Filter Section
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        // Sort Icon
                        Container(
                          width: 40,
                          decoration: BoxDecoration(
                            color: ColorConstant.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: Colors.grey.withValues(alpha: 0.3)),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            onPressed: () {},
                            icon: Icon(Icons.swap_vert,
                                color: ColorConstant.black, size: 20),
                          ),
                        ),
                        SizedBox(width: 8),
                        // Filter Icon
                        Container(
                          width: 40,
                          decoration: BoxDecoration(
                            color: ColorConstant.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: Colors.grey.withValues(alpha: 0.3)),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            onPressed: () {},
                            icon: Icon(Icons.tune,
                                color: ColorConstant.black, size: 20),
                          ),
                        ),
                        SizedBox(width: 8),
                        // Filter Chips
                        _buildFilterChip('All'),
                        SizedBox(width: 8),
                        _buildFilterChip('Open'),
                        SizedBox(width: 8),
                        _buildFilterChip('Work In Progress'),
                        SizedBox(width: 8),
                        _buildFilterChip('Completed'),
                        SizedBox(width: 8),
                        _buildFilterChip('Closed'),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
            // Card with Static Data
            Expanded(
              child: Container(
                color: ColorConstant.white,
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: ListView(
                  children: [
                    _buildHotoCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotoCard() {
    return GestureDetector(
      onTap: () {
        Get.to(() => HotoQuestionsScreen());
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: ColorConstant.white,
        margin: EdgeInsets.only(bottom: 16),
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TText(
                    'Main HT Panel',
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.black,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TText(
                      'Critical',
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.orange[800],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  SizedBox(width: 4),
                  TText(
                    'Building A - Floor 5 Handover',
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                  SizedBox(width: 4),
                  TText(
                    '15 Oct 2025',
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(width: 16),
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  SizedBox(width: 4),
                  TText(
                    '10:30 AM',
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    bool isSelected = selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = label;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? ColorConstant.primary : ColorConstant.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? ColorConstant.primary
                : Colors.grey.withValues(alpha: 0.3),
          ),
        ),
        child: Center(
          child: TText(
            label,
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isSelected ? ColorConstant.white : ColorConstant.black,
            ),
          ),
        ),
      ),
    );
  }
}
