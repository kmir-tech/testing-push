import 'package:flutter/material.dart';
import 'HomePage.dart'; // Import the HomePage

class FeedbackPage extends StatefulWidget {
  @override
  _FeedbackPageState createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  double rating = 3;
  final List<Map<String, dynamic>> reviews = [];
  TextEditingController reviewController = TextEditingController();

  void addReview(String reviewText, double rating) {
    if (reviewText.isNotEmpty) {
      setState(() {
        reviews.add({
          'text': reviewText,
          'rating': rating,
          'date': DateTime.now(),
          'user': 'User ${reviews.length + 1}', // Placeholder username
        });
      });
    }
  }

  double get averageRating {
    if (reviews.isEmpty) return 0;
    return reviews.map((r) => r['rating']).reduce((a, b) => a + b) / reviews.length;
  }

  void openReviewBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        double newRating = rating;
        return Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Write a Review',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              TextField(
                controller: reviewController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Share your experience...',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < newRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () {
                      setState(() {
                        newRating = index + 1.0;
                      });
                    },
                  );
                }),
              ),
              ElevatedButton(
                onPressed: () {
                  addReview(reviewController.text, newRating);
                  reviewController.clear();
                  Navigator.pop(context);
                },
                child: Text('Submit Review'),
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 136, 98, 223),
        title: Text('Rate & Review', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Average Rating Display
              Center(
                child: Column(
                  children: [
                    Text(
                      'Average Rating',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color.fromARGB(255, 88, 0, 143),
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return Icon(
                          index < averageRating ? Icons.star : Icons.star_border,
                          color: const Color.fromARGB(255, 71, 0, 203),
                          size: 28,
                        );
                      }),
                    ),
                    Text(
                      '${averageRating.toStringAsFixed(1)} / 5.0 (${reviews.length} reviews)',
                      style: TextStyle(fontSize: 18, color: const Color.fromARGB(179, 107, 54, 214)),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),

              // Write Review Button
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 168, 54, 255),
                    shape: StadiumBorder(),
                    padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 32.0),
                  ),
                  onPressed: () => openReviewBottomSheet(context),
                  child: Text(
                    'Write a Review',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Customer Reviews
              Text(
                'Customer Reviews',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color.fromARGB(255, 95, 0, 139),
                ),
              ),
              SizedBox(height: 10),
              reviews.isNotEmpty
                  ? ListView.builder(
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: reviews.length,
                      itemBuilder: (context, index) {
                        var review = reviews[index];
                        return Container(
                          padding: EdgeInsets.all(12),
                          margin: EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.brown[300],
                              child: Text(review['user'][0], style: TextStyle(color: Colors.white)),
                            ),
                            title: Text(review['user']),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: List.generate(5, (starIndex) {
                                    return Icon(
                                      starIndex < review['rating'] ? Icons.star : Icons.star_border,
                                      color: Colors.amber,
                                      size: 16,
                                    );
                                  }),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  review['text'],
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${review['date'].toLocal()}'.split(' ')[0],
                                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                ),
                                SizedBox(height: 5),
                                GestureDetector(
                                  child: Text(
                                    "Read More",
                                    style: TextStyle(
                                      color: Colors.blueAccent,
                                      fontSize: 12,
                                    ),
                                  ),
                                  onTap: () {
                                    // Show full review in a dialog
                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: Text(review['user']),
                                        content: Text(review['text']),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(context),
                                            child: Text('Close'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'No reviews yet. Be the first to review!',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
            ],
          ),
        ),
      ),
      // Button to navigate to HomePage
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => HomePage()), // Navigate to HomePage
          );
        },
        child: Icon(Icons.home),
        backgroundColor: Colors.purple[600],
      ),
    );
  }
}