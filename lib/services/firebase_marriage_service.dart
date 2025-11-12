import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/marriage_matching_models.dart';

class FirebaseMarriageService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection references
  static CollectionReference get marriageMatchesCollection =>
      _firestore.collection('marriage_matches');

  static CollectionReference get personProfilesCollection =>
      _firestore.collection('person_profiles');

  // Upload marriage match to Firestore with better error handling
  static Future<String?> uploadMarriageMatch(MarriageMatch match) async {
    try {
      // final user = _auth.currentUser;
      // if (user == null) {
      //   print('No user logged in');
      //   return null;
      // }
      //
      // print('Starting to upload marriage match for user: ${user.uid}');

      // Convert match to JSON and add user metadata
      final matchData = match.toJson();
      matchData['userId'] = "04f93182-636c-4d33-b9fb-c13e07e3b62f";
      matchData['createdAt'] = FieldValue.serverTimestamp();
      matchData['updatedAt'] = FieldValue.serverTimestamp();

      print('Match data prepared: ${matchData.keys}');

      // Add document to Firestore
      final docRef = await marriageMatchesCollection.add(matchData);
      print('Successfully uploaded marriage match with ID: ${docRef.id}');

      return docRef.id;
    } catch (e, stackTrace) {
      print('Error uploading marriage match: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }

  // Get all marriage matches for current user with error handling
  static Stream<List<MarriageMatch>> getMarriageMatchesStream() {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print('No user logged in for matches stream');
        return const Stream.empty();
      }

      print('Setting up matches stream for user: ${user.uid}');

      return marriageMatchesCollection
          .where('userId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .handleError((error) {
        print('Error in matches stream: $error');
      })
          .map((snapshot) {
        print('Received ${snapshot.docs.length} matches from Firestore');
        return snapshot.docs.map((doc) {
          try {
            final data = doc.data() as Map<String, dynamic>;
            return MarriageMatch.fromJson({
              'id': doc.id,
              ...data,
              // Handle Firestore timestamp
              'createdAt': data['createdAt'] != null
                  ? (data['createdAt'] as Timestamp).toDate().toString()
                  : DateTime.now().toString(),
            });
          } catch (e) {
            print('Error parsing match document ${doc.id}: $e');
            // Return a default match if parsing fails
            return MarriageMatch(
              maleProfile: MarriagePersonProfile(
                name: 'Unknown',
                gender: Gender.male,
                birthDate: DateTime.now(),
                birthTime: const TimeOfDay(hour: 12, minute: 0),
                birthPlace: 'Unknown',
              ),
              femaleProfile: MarriagePersonProfile(
                name: 'Unknown',
                gender: Gender.female,
                birthDate: DateTime.now(),
                birthTime: const TimeOfDay(hour: 12, minute: 0),
                birthPlace: 'Unknown',
              ),
              totalGunas: 0,
              minRequiredGunas: 18,
              compatibilityPercentage: 0.0,
              overallMatch: 'Error',
              gunaBreakdown: {},
              doshaAnalysis: {},
              recommendations: ['Error loading match'],
              overallScore: 0,
              mentalCompatibility: 0.0,
              physicalCompatibility: 0.0,
              emotionalCompatibility: 0.0,
              varnaScore: 0,
              vashyaScore: 0,
              taraScore: 0,
              yoniScore: 0,
              grahaMaitriScore: 0,
              ganaScore: 0,
              bhakootScore: 0,
              nadiScore: 0,
              hasManglikDosha: false,
              createdAt: DateTime.now(),
            );
          }
        }).toList();
      });
    } catch (e) {
      print('Error setting up matches stream: $e');
      return const Stream.empty();
    }
  }

  // Get marriage match by ID with error handling
  static Future<MarriageMatch?> getMarriageMatch(String matchId) async {
    try {
      print('Fetching marriage match: $matchId');
      final doc = await marriageMatchesCollection.doc(matchId).get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        print('Found match: ${data['maleProfile']?['name']} & ${data['femaleProfile']?['name']}');

        return MarriageMatch.fromJson({
          'id': doc.id,
          ...data,
          // Handle Firestore timestamp
          'createdAt': data['createdAt'] != null
              ? (data['createdAt'] as Timestamp).toDate().toString()
              : DateTime.now().toString(),
        });
      } else {
        print('Match not found: $matchId');
        return null;
      }
    } catch (e, stackTrace) {
      print('Error getting marriage match: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }

  // Check if collections exist (for debugging)
  static Future<void> debugCollections() async {
    try {
      final matchesSnapshot = await marriageMatchesCollection.limit(1).get();
      final profilesSnapshot = await personProfilesCollection.limit(1).get();

      print('Marriage matches collection exists: ${matchesSnapshot.docs.isNotEmpty}');
      print('Person profiles collection exists: ${profilesSnapshot.docs.isNotEmpty}');
      print('Current user: ${_auth.currentUser?.uid}');
    } catch (e) {
      print('Debug collection check failed: $e');
    }
  }
}