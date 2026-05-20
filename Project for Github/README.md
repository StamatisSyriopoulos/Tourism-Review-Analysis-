# Tourism Review Sentiment Analysis System
Για να βρείτε το Readme θα χρειαστεί να ανοίξετε ολο το project στο VS Code ή να ανοίξετε το φάκελο sentiment backend , έπειτα να ανοίξετε τον φάκελο που θα λέει sentiment mobile και στα αρχεία μέσα θα υπάρχει και το Readme για την λειτουργία της εφαρμογής.


Η παρούσα εφαρμογή δημιουργήθηκε στο πλαίσιο πτυχιακής εργασίας και αφορά την ανάλυση συστήματος τουριστικών αξιολογήσεων με χρήση τεχνικών NLP (Natural Language Processing).

Ο χρήστης μπορεί να εισάγει μία αξιολόγηση ξενοδοχείου ή τουριστικής υπηρεσίας και το σύστημα να εμφανίζει άμεσα αν το περιεχόμενο της αξιολόγησης είναι θετικό, αρνητικό ή ουδέτερο.

Παράλληλα, πραγματοποιείται ανάλυση dataset αξιολογήσεων και εμφάνιση στατιστικών αποτελεσμάτων μέσω γραφημάτων και dashboard.

ΤΕΧΝΟΛΟΓΙΕΣ ΠΟΥ ΧΡΗΣΙΜΟΠΟΙΗΘΗΚΑΝ

- Flutter
- FastAPI
- Python
- TextBlob
- REST API
- CSV Dataset
- NLP Techniques

ΔΟΜΗ PROJECT

sentiment_backend/

- main.py
- booking_reviews.csv
- README.md
- venv/

sentiment_mobile/

- lib/main.dart
- pubspec.yaml

ΒΑΣΙΚΕΣ ΛΕΙΤΟΥΡΓΙΕΣ

- Ανάλυση μεμονωμένης αξιολόγησης
- Ταξινόμηση αξιολόγησης σε Positive / Negative / Neutral
- Εμφάνιση sentiment score
- Ανάλυση dataset τουριστικών αξιολογήσεων
- Στατιστικά αποτελέσματα
- Γραφήματα κατανομής συναισθήματος
- Responsive γραφικό περιβάλλον
- Dark / Light mode

ΕΚΤΕΛΕΣΗ BACKEND (FASTAPI)

1. Άνοιγμα terminal

Μεταβείτε στον φάκελο του project:

 Εντολή 1 : cd sentiment_backend

2. Ενεργοποίηση virtual environment

Εντολή 2 : source venv/bin/activate


3. Εγκατάσταση βιβλιοθηκών

Σε περίπτωση που χρειαστεί:

Εντολή 3 : python -m pip install fastapi uvicorn textblob pandas



4. Εκτέλεση backend server

Εντολή 4 : python -m uvicorn main:app --reload

Αν η εκτέλεση είναι επιτυχής θα εμφανιστεί:

Uvicorn running on http://127.0.0.1:8000


ΕΚΤΕΛΕΣΗ FRONTEND (FLUTTER)

1. Άνοιγμα νέου terminal

Μεταβείτε στον φάκελο:

cd sentiment_mobile


2. Εκτέλεση Flutter εφαρμογής

flutter run -d chrome

Η εφαρμογή θα ανοίξει αυτόματα στον chrome.


ΤΡΟΠΟΣ ΛΕΙΤΟΥΡΓΙΑΣ

Ο χρήστης εισάγει μία αξιολόγηση στο πεδίο κειμένου της εφαρμογής.

Το frontend αποστέλλει την αξιολόγηση στο FastAPI backend μέσω REST API request.

Στη συνέχεια πραγματοποιείται ανάλυση συστήματος με χρήση NLP τεχνικών και TextBlob.

Το αποτέλεσμα επιστρέφεται στην εφαρμογή και εμφανίζεται άμεσα στον χρήστη μαζί με το sentiment score.


DATASET

Για την ανάλυση χρησιμοποιήθηκε dataset τουριστικών αξιολογήσεων σε μορφή CSV.

Το dataset περιλαμβάνει:
- Θετικές αξιολογήσεις
- Αρνητικές αξιολογήσεις
- Ουδέτερες αξιολογήσεις


API ENDPOINTS

POST /analyze
GET /analyze-dataset
GET /hotel-summary
GET /dataset-info


ΣΗΜΕΙΩΣΕΙΣ

Για τη σωστή λειτουργία της εφαρμογής πρέπει πρώτα να εκτελεστεί το backend και στη συνέχεια το Flutter frontend.

Η εφαρμογή αναπτύχθηκε και δοκιμάστηκε σε περιβάλλον macOS με χρήση Visual Studio Code.


Δημιουργός

Σταμάτης Συριόπουλος
Τμήμα Πληροφορικής 3ο Έτος
Πτυχιακή Εργασία 2026