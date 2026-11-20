import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:phrase_client/core/models/auth_tokens.dart';
import 'package:phrase_client/core/models/feature.dart';
import 'package:phrase_client/core/models/plan.dart';
import 'package:phrase_client/core/models/plan_feature.dart';
import 'package:phrase_client/core/models/subscription.dart';
import 'package:phrase_client/core/models/title/title.dart';
import 'package:phrase_client/core/models/translation.dart';
import 'package:phrase_client/core/models/user.dart';
import 'package:phrase_client/core/network/api_response.dart';

void main() {
  test('feature response shape matches backend', () {
    final json = jsonDecode('''
      {
        "name": "Cards",
        "description": "Vocabulary cards",
        "quantity": 30,
        "unit": "request",
        "id": 1,
        "created_at": "2026-10-13T22:24:57.675205"
      }
    ''') as Map<String, dynamic>;
    final feature = Feature.fromJson(json);
    expect(feature.id, 1);
    expect(feature.name, 'Cards');
    expect(feature.quantity, 30);
    expect(feature.unit, 'request');
    expect(feature.quantityLabel, '30 requests');
  });

  test('plan and grouped plan-feature shapes match backend', () {
    final planJson = jsonDecode('''
      {
        "name": "Popular",
        "price_amount": 150.0,
        "benefit": "Full ai chat and Full cards",
        "status": "active",
        "plan_billing_type": "monthly",
        "id": 8,
        "author_id": 2,
        "price_currency": "INR",
        "created_at": "2026-11-17T17:08:25.167424+05:30",
        "updated_at": "2026-11-17T17:08:25.167432+05:30"
      }
    ''') as Map<String, dynamic>;
    final plan = Plan.fromJson(planJson);
    expect(plan.id, 8);
    expect(plan.priceAmount, 150);
    expect(plan.status, 'active');
    expect(plan.planBillingType, 'monthly');
    expect(plan.priceLabel, 'INR 150.00 / month');

    final groupedJson = jsonDecode('''
      {
        "plan_id": 8,
        "author_id": 2,
        "name": "Popular",
        "price_amount": 150,
        "benefit": "Full ai chat",
        "status": "active",
        "plan_billing_type": "monthly",
        "created_at": "2026-11-17T17:08:25.167424+05:30",
        "update_at": "2026-11-17T17:08:25.167432+05:30",
        "features": [
          {
            "name": "ai_chat",
            "description": "AI chat",
            "quantity": 30,
            "unit": "tokens",
            "id": 2,
            "created_at": "2026-10-15T13:31:39.972400",
            "plan_feature_id": 5
          }
        ]
      }
    ''') as Map<String, dynamic>;
    final grouped = PlanWithFeatures.fromJson(groupedJson);
    expect(grouped.planId, 8);
    expect(grouped.features.single.planFeatureId, 5);
    expect(grouped.features.single.id, 2);
    expect(grouped.features.single.quantityLabel, '30 tokens');
  });

  test('bare-list and paginated envelopes parse correctly', () {
    final bare = ApiResponse.fromDioData(
      jsonDecode('[{"id": 1, "name": "Cards"}]'),
    );
    expect(bare.data, isA<List<dynamic>>());

    final emptySubscription = ApiResponse.fromDioData(
      jsonDecode('{"data": [], "message": "User has no subscriptions"}'),
    );
    expect(emptySubscription.data, isA<List<dynamic>>());
    expect(emptySubscription.data, isEmpty);

    final pageJson = jsonDecode('''
      {
        "items": [
          {
            "uid": "1b92ebca-29ee-46d0-bb12-3f45b1661b58",
            "title": "testing new new steam feature",
            "updated_at": "2026-10-22T14:31:56.593710",
            "created_at": "2026-10-22T14:31:56.593705"
          }
        ],
        "after_uid": "cf1ffaaf-afc7-49f0-90fc-4b339434e3a0",
        "after_date": 1789728800.934265,
        "has_more": false
      }
    ''') as Map<String, dynamic>;
    final page = Page.fromJson<ChatSession>(pageJson, ChatSession.fromJson);
    expect(page.items.single.uid, '1b92ebca-29ee-46d0-bb12-3f45b1661b58');
    expect(page.hasMore, isFalse);
    expect(page.afterUid, 'cf1ffaaf-afc7-49f0-90fc-4b339434e3a0');
  });

  test('user, subscription and title schemas parse correctly', () {
    final userJson = jsonDecode('''
      {
        "id": 1,
        "email": "java@gmail.com",
        "name": "Java Sharma",
        "provider": "local",
        "is_verified": false,
        "account_status": "active",
        "role": "admin",
        "native_language": "en",
        "created_at": "2026-08-31T23:32:55.373154+05:30",
        "updated_at": "2026-08-31T23:32:55.373160+05:30"
      }
    ''') as Map<String, dynamic>;
    final user = User.fromJson(userJson);
    expect(user.role, 'admin');
    expect(user.nativeLanguage, 'en');
    expect(user.displayName, 'Java Sharma');

    final subscriptionJson = jsonDecode('''
      {
        "id": 1,
        "user_id": 1,
        "plan_id": 8,
        "provider": "dodo",
        "provider_sub_id": "sub_1",
        "status": "active",
        "quantity": 1,
        "current_period_start": "2026-11-20T00:00:00+05:30",
        "current_period_end": "2026-12-20T00:00:00+05:30",
        "cancel_at_period_end": false,
        "canceled_at": null,
        "version": 1,
        "created_at": "2026-11-20T00:00:00+05:30",
        "updated_at": "2026-11-20T00:00:00+05:30"
      }
    ''') as Map<String, dynamic>;
    final subscription = Subscription.fromJson(subscriptionJson);
    expect(subscription.planId, 8);
    expect(subscription.isActive, isTrue);

    final titleJson = jsonDecode('''
      {
        "id": "123456",
        "type": "movie",
        "attributes": {
          "title": "Example",
          "year": 2024,
          "subtitles_count": 12,
          "seasons_count": 0,
          "subtitles_counts": {"en": 12},
          "imdb_id": 123456,
          "feature_id": "123456",
          "title_aka": [],
          "img_url": "https://example.test/poster.jpg"
        }
      }
    ''') as Map<String, dynamic>;
    final title = Title.fromJson(titleJson);
    expect(title.attributes.imdbIdString, '123456');
    expect(title.attributes.seasonNumber, isNull);
  });

  test('chat message page parses newest-first items and keyset cursor', () {
    final json = jsonDecode('''
      {
        "items": [
          {
            "id": 244,
            "message_uid": "3684db1d-1ef3-4643-8621-53dc5036c3c4",
            "role": "assistant",
            "status": "success",
            "content": "Hello there",
            "created_at": "2026-11-02T17:36:40.217090",
            "updated_at": "2026-11-02T17:36:40.217098"
          },
          {
            "id": 243,
            "message_uid": "5c05bc21-9561-493f-b67a-6cdcdb7696f3",
            "role": "user",
            "status": "success",
            "content": "hi",
            "created_at": "2026-11-02T17:36:32.993048",
            "updated_at": "2026-11-02T17:36:41.246443"
          }
        ],
        "after_uid": 243,
        "after_date": 1793645792.993048,
        "has_more": true
      }
    ''') as Map<String, dynamic>;
    final page = Page.fromJson<Map<String, dynamic>>(json, (e) => e);
    expect(page.items.first['id'], 244);
    expect(page.items.last['role'], 'user');
    expect(page.hasMore, isTrue);
    expect(page.afterUid, '243');
    expect(page.afterDate, 1793645792.993048);
  });

  test('translation schema parses correctly', () {
    final json = jsonDecode('''
      {
        "id": 42,
        "content_uid": "3f45b166-1b58-46d0-9b12-29ee1b92ebca",
        "language": "en",
        "difficulty_level": "medium",
        "category": "phrasal_verb",
        "original_sentence_or_word": "break the ice",
        "source_sentence": "She told a joke to break the ice.",
        "canonical_form": "break the ice",
        "explanation": ["To start a conversation."],
        "speech_register": ["informal"],
        "tone": ["friendly"],
        "confidence": "high",
        "context_note": null,
        "usage": [
          {"type": "Example", "explanation": "He broke the ice with a joke."}
        ]
      }
    ''') as Map<String, dynamic>;
    final translation = Translation.fromJson(json);
    expect(translation.contentUid, isNotEmpty);
    expect(translation.languageCode, 'en');
    expect(translation.categoryLabel, 'Phrasal Verb');
    expect(translation.usage.single.type, 'Example');
  });
}
