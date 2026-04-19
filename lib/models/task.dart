class Task {
  String title;
  String priority; 
  DateTime? dueDate;
  String status;


  // bool isCompleted;
  // bool isDeleted;


  Task(
    this.title, 
    this.priority, 
    this.dueDate,
    this.status,
    
  
    


    );
}

/* 
Current Date/Time: Use DateTime.now() to get the current moment.
Specific Date: Create a custom date using the constructor: DateTime(2024, 12, 25).
Parsing Strings: Convert a standard ISO 8601 string to a date: DateTime.parse("2024-05-10").
Formatting: To display a DateTime in a human-readable format (like "MM/DD/YYYY"), you typically use the DateFormat class from the intl package. 
*/
