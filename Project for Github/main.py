from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from textblob import TextBlob
import csv

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


def get_review_text(row):
    possible_review_columns = [
        "Review",
        "review",
        "reviews.text",
        "text",
        "Text"
    ]

    for col in possible_review_columns:
        if col in row and row[col]:
            return row[col].strip()

    return None


def get_rating_value(row):
    possible_rating_columns = [
        "Rating",
        "rating",
        "reviews.rating",
        "score",
        "Score"
    ]

    for col in possible_rating_columns:
        if col in row and row[col]:
            try:
                return float(row[col])
            except ValueError:
                return None

    return None


def classify_sentiment_from_score(score):
    if score > 0:
        return "positive"
    elif score < 0:
        return "negative"
    else:
        return "neutral"


def classify_hybrid_sentiment(sentiment_score, rating):
    if rating is not None:
        if rating >= 4:
            return "positive"
        elif rating <= 2:
            return "negative"
        else:
            return "neutral"

    return classify_sentiment_from_score(sentiment_score)


@app.get("/")
def home():
    return {"message": "Tourism Review Analysis API"}


@app.post("/analyze")
def analyze_review(review: str):
    blob = TextBlob(review)
    sentiment_score = blob.sentiment.polarity
    sentiment = classify_sentiment_from_score(sentiment_score)

    return {
        "review": review,
        "sentiment": sentiment,
        "score": sentiment_score
    }


@app.get("/analyze-dataset")
def analyze_dataset():
    positive = 0
    negative = 0
    neutral = 0
    total = 0

    with open("booking_reviews.csv", newline="", encoding="utf-8-sig") as csvfile:
        reader = csv.DictReader(csvfile)

        for row in reader:
            review = get_review_text(row)

            if not review:
                continue

            rating = get_rating_value(row)
            blob = TextBlob(review)
            sentiment_score = blob.sentiment.polarity
            sentiment = classify_hybrid_sentiment(sentiment_score, rating)

            if sentiment == "positive":
                positive += 1
            elif sentiment == "negative":
                negative += 1
            else:
                neutral += 1

            total += 1

    return {
        "total_reviews": total,
        "positive_reviews": positive,
        "negative_reviews": negative,
        "neutral_reviews": neutral
    }


@app.get("/hotel-summary")
def hotel_summary():
    hotel_stats = {}

    with open("booking_reviews.csv", newline="", encoding="utf-8-sig") as csvfile:
        reader = list(csv.DictReader(csvfile))

        for i, row in enumerate(reader):
            review = get_review_text(row)

            if not review:
                continue

            rating = get_rating_value(row)

            # Synthetic grouping επειδή το dataset δεν έχει πραγματικά hotel names
            hotel = f"Hotel {chr(65 + (i % 5))}"  # Hotel A, B, C, D, E

            blob = TextBlob(review)
            sentiment_score = blob.sentiment.polarity
            sentiment = classify_hybrid_sentiment(sentiment_score, rating)

            if hotel not in hotel_stats:
                hotel_stats[hotel] = {
                    "total_reviews": 0,
                    "positive_reviews": 0,
                    "negative_reviews": 0,
                    "neutral_reviews": 0,
                    "total_score": 0.0
                }

            hotel_stats[hotel]["total_reviews"] += 1
            hotel_stats[hotel]["total_score"] += sentiment_score

            if sentiment == "positive":
                hotel_stats[hotel]["positive_reviews"] += 1
            elif sentiment == "negative":
                hotel_stats[hotel]["negative_reviews"] += 1
            else:
                hotel_stats[hotel]["neutral_reviews"] += 1

    if not hotel_stats:
        return {
            "hotels": {},
            "best_hotel": None,
            "worst_hotel": None
        }

    for hotel in hotel_stats:
        total = hotel_stats[hotel]["total_reviews"]
        avg = hotel_stats[hotel]["total_score"] / total
        hotel_stats[hotel]["average_sentiment"] = round(avg, 2)
        del hotel_stats[hotel]["total_score"]

    best_hotel = max(
        hotel_stats.items(),
        key=lambda x: x[1]["average_sentiment"]
    )

    worst_hotel = min(
        hotel_stats.items(),
        key=lambda x: x[1]["average_sentiment"]
    )

    return {
        "hotels": hotel_stats,
        "best_hotel": {
            "name": best_hotel[0],
            "average_sentiment": best_hotel[1]["average_sentiment"]
        },
        "worst_hotel": {
            "name": worst_hotel[0],
            "average_sentiment": worst_hotel[1]["average_sentiment"]
        }
    }


@app.get("/dataset-info")
def dataset_info():
    with open("booking_reviews.csv", newline="", encoding="utf-8-sig") as csvfile:
        reader = csv.DictReader(csvfile)
        columns = reader.fieldnames

    return {
        "columns": columns
    }