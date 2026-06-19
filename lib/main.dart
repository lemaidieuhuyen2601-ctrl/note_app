import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        fontFamily: 'Poppins',
      
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo '),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  TextEditingController searchController = TextEditingController();

  List<Map<String, String>> dataList = [];

  final int totalItemShow = 10;
  int visibleCount = 10;
  final ScrollController _controller = ScrollController();

  bool isLoading = false;

  String selectedCategory = "Tất cả";
  // final ScrollController _tagController = ScrollController();

  @override
  void initState() {
    super.initState();

    // dataList = List.generate(40, (index) {
    //   return {
    //     'field1': 'Item ${index + 1}',
    //     'field2': 'Mô tả ${index + 1}',
    //   };
    // }).reversed.toList(); // 👈 đảo để mới nhất lên đầu

    // 👇 giới hạn hiển thị ban đầu
    visibleCount = dataList.length < totalItemShow ? dataList.length : totalItemShow;

    _controller.addListener(_scrollListener);

    // field1Controller.addListener(_checkEmpty);

    // field1Controller.addListener(() => setState(() {}));
  }

  void _scrollListener() async {
    if (_controller.position.pixels >=
        _controller.position.maxScrollExtent - 100) {

      final currentLength = getFilteredList().length;

      if (isLoading || visibleCount >= currentLength) return; //sửa dataList -> currentList do đang là filteredList tránh bug load sai

      setState(() {
        isLoading = true;
      });

      // ⏳ delay để thấy loading
      await Future.delayed(Duration(seconds: 1));

      final newLength = getFilteredList().length;

      if (visibleCount < newLength) { //sửa dataList -> currentList do đang là filteredList tránh bug load sai
        setState(() {
          visibleCount += totalItemShow;

          if (visibleCount > newLength) {
            visibleCount = newLength;
          }

          isLoading = false;
        });
      }
    }
  }

  List<Map<String, String>> getFilteredList() {
    String keyword = searchController.text.toLowerCase();
    
    List<Map<String, String>> filteredList = dataList;

    // lọc theo category
    if (selectedCategory != "Tất cả") {
      filteredList = filteredList.where((item) {
        return item['category'] == selectedCategory;
      }).toList();
    }

    // lọc theo search
    if (keyword.isNotEmpty) {
      filteredList = filteredList.where((item) {
        return (item['title'] ?? "").toLowerCase().contains(keyword) ||
               (item['content'] ?? "").toLowerCase().contains(keyword);
      }).toList();
    }

    return filteredList;

    // if (keyword.isEmpty) return dataList;

    // return dataList.where((item) {
    //   return (item['title'] ?? "").toLowerCase().contains(keyword) ||
    //         (item['content'] ?? "").toLowerCase().contains(keyword);
    // }).toList();
  }

  @override
  void dispose() {
    _controller.dispose();
    // _tagController.dispose();
    // field1Controller.dispose();
    super.dispose();
  }

  int? editingIndex; // dùng để biết đang edit item nào

  // void addOrUpdateItem() {
  //   String text1 = field1Controller.text;
  //   String text2 = field2Controller.text;

  //   // 👇 nếu rỗng thì reset trạng thái edit
  //   if (text1.isEmpty || text2.isEmpty) {
  //     setState(() {
  //       editingIndex = null;
  //     });
  //     return;
  //   }

  //   setState(() {

  //     if (visibleCount > dataList.length) {
  //       visibleCount = dataList.length;
  //     }

  //     if (editingIndex == null) {
  //       // ➕ thêm mới
  //       dataList.insert(0, {
  //         'field1': text1,
  //         'field2': text2,
  //       });
  //     } else {
  //       // ✏️ cập nhật
  //       dataList[editingIndex!] = {
  //         'field1': text1,
  //         'field2': text2,
  //       };
  //       editingIndex = null;
  //     }
  //   });

  //   field1Controller.clear();
  //   field2Controller.clear();
  // }

  void deleteItem(int index) {

    setState(() {
      dataList.removeAt(index);

      // 👇 đảm bảo visibleCount không vượt quá length
      if (visibleCount > dataList.length) {
        visibleCount = dataList.length;
      }

      // // 👇 nếu đang edit item này thì reset
      // if (editingIndex == index) {
      //   editingIndex = null;
      //   field1Controller.clear();
      //   field2Controller.clear();
      // }

      // 👇 nếu index bị lệch (rất quan trọng)
      else if (editingIndex != null && editingIndex! > index) {
        editingIndex = editingIndex! - 1;
      }
    });
  }

  void goToAddPage() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddPage()),
    );

    if (result != null) {
      setState(() {
        dataList.insert(0, result); // thêm dữ liệu mới
        visibleCount = dataList.length < totalItemShow
          ? dataList.length
          : totalItemShow;
      });
    }
  }

  void editItem(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPage(
          oldData: dataList[index], // 👈 truyền dữ liệu cũ
        ),
      ),
    );

    if (result != null) {
      setState(() {
        dataList[index] = result; // 👈 cập nhật lại item

        // nếu bạn đang dùng pagination
        visibleCount = dataList.length < totalItemShow
            ? dataList.length
            : visibleCount;
      });
    }
  }

  Color getCategoryColor(String category) {         //Hàm lấy màu theo category
    switch (category) {
      case "Công việc":
        return Colors.red;

      case "Cá nhân":
        return Colors.blue;

      case "Ý tưởng":
        return Colors.green;

      case "Học tập":
        return Colors.purple;

      default:
        return Colors.grey;
    }
  }
////
  Widget buildCategoryChip(String category) {
    bool isSelected = selectedCategory == category;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = category;
          visibleCount = totalItemShow;
        });
      },

      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 12,
        ),

        decoration: BoxDecoration(
          color: isSelected
              ? Colors.black
              : Colors.white,

          borderRadius: BorderRadius.circular(25),

          border: Border.all(
            color: const Color.fromARGB(255, 205, 205, 205),
          ),
        ),

        child: Text(
          category,

          style: TextStyle(
            color: isSelected
                ? Colors.white
                : const Color.fromARGB(243, 83, 96, 112),

            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
////

  @override
  Widget build(BuildContext context) {
    final currentList = getFilteredList();

    return Scaffold(
      backgroundColor: const Color(0xFFEAF1F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEAF1F4),
      ),

      body: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Text(
                  "Ghi chú",
                  style: TextStyle(
                    fontSize: 45,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                Transform.translate(      //dùng để điều chỉnh trái/phải hoặc trên/dưới
                  offset: Offset(0, 25),       // trái/phải - trên/dưới

                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 25,

                    child: Icon(
                      Icons.more_vert,
                      color: Color(0xFF334155),
                      size: 25,
                    ),
                  ),
                ),
              ],
            ),
            
            Transform.translate(
              offset: Offset(0, -5),
              child: Text(
                searchController.text.isEmpty
                    ? "${dataList.length} ghi chú"
                    : "${getFilteredList().length} ghi chú cho \"${searchController.text}\"",
                    
                style: TextStyle(
                  fontSize: 17,
                  color: const Color.fromARGB(255, 76, 96, 105),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            
            SizedBox(height: 18),

            TextField(
              controller: searchController,
              decoration: InputDecoration(
                
                hintText: "Tìm kiếm ghi chú...",
                hintStyle: TextStyle(color: Color.fromARGB(255, 92, 107, 130), fontSize: 20),

                contentPadding: EdgeInsets.symmetric(vertical: 17), //tạo khoảng trống bên trong TextField theo chiều dọc

                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Color.fromARGB(255, 125, 141, 166),
                  size: 28,
                ),

                filled: true,                         // đổ màu nền
                fillColor: Color.fromARGB(255, 219, 226, 233),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),  // bo góc
                  borderSide: BorderSide.none,   //xóa viền
                ),
              ),

              onChanged: (_) {
                setState(() {
                  visibleCount = totalItemShow; // 👈 reset khi search // 👈 mỗi lần gõ là list update ngay
                });
              },
            ),

            SizedBox(height: 20),
///////////
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                  
                children: [
                  buildCategoryChip("Tất cả"),

                  SizedBox(width: 8),

                  buildCategoryChip("Công việc"),

                  SizedBox(width: 8),

                  buildCategoryChip("Cá nhân"),

                  SizedBox(width: 8),

                  buildCategoryChip("Ý tưởng"),

                  SizedBox(width: 8),

                  buildCategoryChip("Học tập"),
                ],
              ),
            ),

            SizedBox(height: 40),

            Expanded(
              child: currentList.isEmpty
                ? Center(
                  child: Transform.translate(
                    offset: Offset(0, -60),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 100,
                          decoration: BoxDecoration(
                                      color: Color.fromARGB(255, 222, 228, 236),
                                      borderRadius: BorderRadius.circular(25),
                          ),
                            
                          child: Icon(Icons.search_rounded, size: 45, color: const Color.fromARGB(255, 161, 161, 168)),
                        ),

                        SizedBox(height: 15),

                        Text(
                          "Không tìm thấy ghi chú nào",
                          style: TextStyle(
                            fontSize: 20, 
                            fontWeight: FontWeight.w500,
                            color: Color.fromARGB(255, 178, 183, 186)),
                        ),
                      ],
                    ),
                  ),    
                )
                : Stack(               //cho phép chồng widget lên nhau
                    children: [
                      ScrollbarTheme(
                        data: ScrollbarThemeData(
                          thumbColor:
                            WidgetStateProperty.all(const Color.fromARGB(255, 127, 127, 127)),

                            thickness:
                              WidgetStateProperty.all(12),

                            radius: Radius.circular(10),
                        ),
            /////             
                        child: Scrollbar(
                          controller: _controller,
                          thumbVisibility: true,      //luôn hiện thanh scroll
                          thickness: 12,
                          radius: Radius.circular(15),
                          // thumbColor: WidgetStateProperty.all(Colors.grey),
                            
                          child: Padding(
                            padding: EdgeInsets.only(right: 20),

                            child: ListView.builder(
                              controller: _controller, // 👈 thêm dòng này
                              itemCount: visibleCount < currentList.length ? visibleCount + 1 : currentList.length, 
                              // itemCount: dataList.length,
                              itemBuilder: (context, index) {
                                if (index >= visibleCount) {
                                    // return Center(child: Text("Đang tải thêm..."));
                                  return Center(
                                    child: isLoading
                                        ? CircularProgressIndicator()
                                        : SizedBox(),
                                  );
                                }                

                                final item = currentList[index]; // 👈 QUAN TRỌNG

                                return Container(
                                  margin: EdgeInsets.only(bottom: 12),
                                    
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(25),

                                      // boxShadow: [
                                      //   BoxShadow(
                                      //     color: Colors.black12,
                                      //     blurRadius: 4,
                                      //     offset: Offset(0, 2),
                                      //   ),
                                      // ],
                                  ),

                                  child: ClipRRect(     //CẮT widget bên trong theo bo góc (borderRadius)
                                    borderRadius: BorderRadius.circular(20),

                                    child: Stack(
                                      children: [
                                        // 🟪 thanh tím nằm TRONG card
                                        Positioned(
                                          left: 0,
                                          top: 0,
                                          bottom: 0,

                                          child: Container(
                                            width: 6,
                                            color:  getCategoryColor(item['category'] ?? "",),     //đổi màu theo category
                                          ),
                                        ),
//const Color.fromARGB(255, 231, 219, 245)
                                        ListTile(
                                          contentPadding: EdgeInsets.only(left: 30, right: 30, top: 20, bottom: 20),

                                          title: Text(
                                            item['title'] ?? "",
                                            style: TextStyle(
                                              fontSize: 25,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                            
                                          subtitle: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(item['content'] ?? "",
                                                style: TextStyle(
                                                  fontSize: 18,
                                                ),
                                              ),

                                              SizedBox(height: 15),

                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.access_time,
                                                    color: Color.fromARGB(255, 143, 163, 192),
                                                    size: 20,
                                                  ), 

                                                  SizedBox(width: 5),

                                                  Text(
                                                    item['shortDate'] ?? "",
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w900,
                                                      color: Color.fromARGB(255, 127, 145, 171),
                                                    ),
                                                  ),

                                                  SizedBox(width: 15),

                                                  Container(
                                                    padding: EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),

                                                    decoration: BoxDecoration(
                                                      color: getCategoryColor(
                                                        item['category'] ?? "",
                                                      ).withValues(alpha: 0.15),  //  tạo một màu mới với độ 
                                                                                  // trong suốt (alpha) khác đi

                                                       borderRadius: BorderRadius.circular(10),  
                                                    ),

                                                    child: Text(
                                                      (item['category'] ?? "").toUpperCase(),  //in hoa toàn bộ chữ
                                                        
                                                      style: TextStyle(
                                                        color: getCategoryColor(
                                                          item['category'] ?? "",
                                                        ),
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 12,
                                                      ),
                                                    ),

                                                  ),
                                                ],
                                              ),
                                                  
                                            ],
                                          ),
                                              
                                          // 👇 nhấn để edit
                                          onTap: () => editItem(dataList.indexOf(item)),       //Bắt sự kiện bấm vào item
                                                                                                //(index) -> (dataList.indexOf(item)) tránh bug do lúc này đang là filteredList
                                          // 👇 nút xóa
                                          trailing: IconButton(
                                            icon: Icon(Icons.delete, color: Colors.blueGrey),
                                            onPressed: () => deleteItem(dataList.indexOf(item)),
                                          ),

                                        ),
                                      ],
                                    ),
                                  ),
                                    
                                );

                              },
                            ),
                          ),
                        ),
                      ),
                      
                      // 🔼 mũi tên trên
                      Positioned(             // đặt widget ở vị trí chính xác trong Stack
                        right: 8,
                        top: 0,
                        bottom: 0,

                        child: SizedBox(
                          width: 13,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              // 🔼
                              Transform.translate(    // chỉnh vị trí icon
                                offset: Offset(0, -25),
                                child: Icon(
                                  Icons.arrow_drop_up,
                                  color: const Color.fromARGB(255, 127, 127, 127),
                                  size: 30,
                                ),
                              ),

                              // 🔽
                              Icon(
                                Icons.arrow_drop_down,
                                color: const Color.fromARGB(255, 127, 127, 127),
                                size: 30,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // // 🔽 mũi tên dưới
                      // Positioned(
                      //   right: 1,
                      //   bottom: 2,

                      //   child: Icon(
                      //     Icons.arrow_drop_down,
                      //     color: Colors.grey,
                      //     size: 30,
                      //   ),
                      // ),

                    ],
                  ),
            ),
          ],
        ),
      ),

      floatingActionButton: Transform.translate(  //chỉnh vị trí nút
        offset: Offset(-20, -20),

        child: SizedBox(     //nút to hơn
          width: 85,
          height: 85,

          child: FloatingActionButton(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(33),
            ),
            onPressed: goToAddPage,
            backgroundColor: const Color.fromARGB(255, 25, 86, 254),
            child: Icon(Icons.add, color: Colors.white, size: 40), // nút +
          ),
        ),
      ),

    );
  }
}

//------------------------------------------------------------------

class AddPage extends StatefulWidget {
  final Map<String, String>? oldData;
  const AddPage({super.key, this.oldData});          //Sửa AddPage để nhận dữ liệu

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  TextEditingController titleController = TextEditingController();
  TextEditingController contentController = TextEditingController();

  String fullDate = "";
  String shortDate = "";

  String selectedCategory = "Cá nhân";

  @override
  void initState() {
    super.initState();

    DateTime now = DateTime.now();

    List<String> weekdays = [
      "THỨ HAI",
      "THỨ BA",
      "THỨ TƯ",
      "THỨ NĂM",
      "THỨ SÁU",
      "THỨ BẢY",
      "CHỦ NHẬT",
    ];

    fullDate =
        "${weekdays[now.weekday - 1]}, ${now.day} THÁNG ${now.month}, ${now.year}";

    shortDate = "${now.day} - ${now.month.toString().padLeft(2, '0')}";

    if (widget.oldData != null) {
      titleController.text = widget.oldData!['title'] ?? '';
      contentController.text = widget.oldData!['content'] ?? '';

      fullDate = widget.oldData!['fullDate'] ?? fullDate;
      shortDate = widget.oldData!['shortDate'] ?? shortDate;
    }

  }

  void saveData() {
    if (titleController.text.isEmpty || contentController.text.isEmpty) {
      return;
    }

    Navigator.pop(context, {
      'title': titleController.text,           //Đổ dữ liệu cũ vào TextField
      'content': contentController.text,
      'fullDate': fullDate,
      'shortDate': shortDate,
      'category': selectedCategory,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 8,    //Ghi chú gần mũi tên hơn, khoảng cách giữa nút back và title

        leading: IconButton(            //đổi icon lui về màn hình 1 = dùng leading
          onPressed: () {
            Navigator.pop(context);
          },

          icon: Icon(Icons.arrow_back_ios_new_rounded, color: const Color.fromARGB(255, 0, 68, 255), size: 26,),
        ),

        title: Text(
          // widget.oldData == null ? "Thêm ghi chú" : "Sửa ghi chú",
          "Ghi chú",
          style: TextStyle(
            color: const Color.fromARGB(255, 0, 68, 255),
            fontWeight: FontWeight.w500,
            fontSize: 20,
          ),
        ),
        
        bottom: PreferredSize(              //tạo viền dưới appBar
          preferredSize: Size.fromHeight(20),

          child: Container(
            color: Color.fromARGB(255, 208, 221, 234),
            height: 1,
          ),
        ),
        
        actions: [
          IconButton(
            icon: Icon(
              Icons.delete_outline_sharp,
              size: 27,
              color: Color(0xFF94A3B8),
              ),
            onPressed: () { },
          ),

          SizedBox(width: 5),

          IconButton(
            icon: Icon(
              Icons.share_outlined,
              size: 27,
              color: Color(0xFF94A3B8),
              ),
            onPressed: () { },
          ),

          Padding(
            padding: EdgeInsets.only(left: 5, right: 20),
            
            child: ElevatedButton(
              onPressed: saveData,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 0, 68, 255),
                minimumSize: Size(85, 50),
              ),

              child: Text(
                "Lưu",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ),

          ),
        ],
      ),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            SizedBox(
              width: 170,
              child: IntrinsicWidth(
                child: DropdownButtonFormField<String>(
                  initialValue: selectedCategory,

                  icon: SizedBox.shrink(),

                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    prefixIcon: Icon(Icons.sell_outlined),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                        width: 1.5,
                      ),
                      
                      // borderSide: BorderSide.none,
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(
                        color: Colors.grey.shade400,
                        width: 1.5,
                      ),
                    ),

                  ),
                
                  items: [
                    DropdownMenuItem(
                      value: "Công việc",
                      child: Text("Công việc"),
                    ),

                    DropdownMenuItem(
                      value: "Cá nhân",
                      child: Text("Cá nhân"),
                    ),

                    DropdownMenuItem(
                      value: "Ý tưởng",
                      child: Text(
                        "Ý tưởng",
                        
                        ),
                      
                    ),

                    DropdownMenuItem(
                      value: "Học tập",
                      child: Text("Học tập"),
                    ),
                  ],

                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
                    });
                  },
                ),
              ),
              
            ),

            TextField(
              controller: titleController,
              maxLines: null, // 👈 cho phép xuống dòng vô hạn
              keyboardType: TextInputType.multiline, // 👈 bàn phím dạng nhiều dòng
              decoration: InputDecoration(
                // labelText: "Tiêu đề",
                hintText: "Tiêu đề",
                hintStyle: TextStyle(
                  color: Color.fromARGB(255, 184, 195, 214), 
                  fontSize: 40, 
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
                
                border: InputBorder.none,
                // suffixIcon: IconButton(
                //   icon: Icon(Icons.clear), // dấu ❌
                //   onPressed: () {
                //     titleController.clear(); // xoá toàn bộ chữ
                //   },
                // ),
              ),
              style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  
              ),
            ),

            // SizedBox(height: 20),

            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: Color.fromARGB(255, 143, 163, 192),
                  size: 17,
                ),

                SizedBox(width: 5),

                Text(
                  fullDate,
                  style: TextStyle(
                    color: Color.fromARGB(255, 143, 163, 192),
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                  
                ),

              ],
            ),
            
            SizedBox(height: 30),

            TextField(
              controller: contentController,
              maxLines: null, // 👈 cho phép xuống dòng vô hạn
              keyboardType: TextInputType.multiline, // 👈 bàn phím dạng nhiều dòng
              
              decoration: InputDecoration(
                // labelText: "Nội dung",
                hintText: "Bắt đầu viết...",
                hintStyle: TextStyle(
                  color: Color.fromARGB(255, 194, 205, 222), 
                  fontSize: 23, 
                  letterSpacing: -0.5,
                ),

                border: InputBorder.none,
              ),

              style: TextStyle(
                  fontSize: 20,                
                ),
            ),
            
          ],
        ),
      ),

      bottomNavigationBar: Container(
        height: 70,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Color.fromARGB(255, 208, 221, 234),
              width: 1,
            ),
          ),
        ),

        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),

          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, /// icon bên trái, text bên phải 

            children: [
              Row(                                //cho icon vào row riêng để có cụm icon ở bên trái, text bên phải
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.sell_outlined,
                      size: 30,
                      color: Color.fromARGB(255, 143, 163, 192),
                      ),
                    onPressed: () { },
                  ),

                  // SizedBox(width: 10),
                  IconButton(
                    icon: Icon(
                      Icons.save_outlined,
                      size: 30,
                      color: Color(0xFF94A3B8),
                      ),
                    onPressed: () { },
                  ),
                ]
              ),

              Text(
                "GHI CHÚ THÔNG MINH",
                style: TextStyle(
                  fontSize: 13,
                  color: Color.fromARGB(255, 191, 206, 227),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,

                ),
              ),
            ]

          ),
          
        ),
          

      ),
    );
  }
}
