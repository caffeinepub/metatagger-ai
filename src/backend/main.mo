import Array "mo:core/Array";
import Map "mo:core/Map";
import Principal "mo:core/Principal";
import Runtime "mo:core/Runtime";
import Nat "mo:core/Nat";
import Iter "mo:core/Iter";

import MixinAuthorization "authorization/MixinAuthorization";
import AccessControl "authorization/access-control";

actor {
  // User Profile Type
  public type UserProfile = {
    email : Text;
    name : Text;
    createdAt : Nat;
  };

  // Analysis Result Type
  public type AnalysisResult = {
    content : Text;
    seoTags : [Text];
    category : Text;
    keywords : [Text];
    readTimeMinutes : Nat;
    summary : Text;
    suggestedTitle : Text;
    confidenceScore : Nat;
    timestamp : Nat;
  };

  // Persisted Data Structures
  let userProfiles = Map.empty<Principal, UserProfile>();
  let analysisHistory = Map.empty<Principal, [AnalysisResult]>();

  // Initialize authentication system state
  let accessControlState = AccessControl.initState();
  include MixinAuthorization(accessControlState);

  // User Profile Management Functions
  public query ({ caller }) func getCallerUserProfile() : async ?UserProfile {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Runtime.trap("Unauthorized: Only users can view profiles");
    };
    userProfiles.get(caller);
  };

  public query ({ caller }) func getUserProfile(user : Principal) : async ?UserProfile {
    if (caller != user and not AccessControl.isAdmin(accessControlState, caller)) {
      Runtime.trap("Unauthorized: Can only view your own profile");
    };
    userProfiles.get(user);
  };

  public shared ({ caller }) func saveCallerUserProfile(profile : UserProfile) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Runtime.trap("Unauthorized: Only users can save profiles");
    };
    userProfiles.add(caller, profile);
  };

  // Content Analysis Functions
  public shared ({ caller }) func submitAnalysis(
    content : Text,
    seoTags : [Text],
    category : Text,
    keywords : [Text],
    readTimeMinutes : Nat,
    summary : Text,
    suggestedTitle : Text,
    confidenceScore : Nat,
  ) : async () {
    if (not AccessControl.hasPermission(accessControlState, caller, #user)) {
      Runtime.trap("Unauthorized: You must be logged in to submit content for analysis");
    };

    let result : AnalysisResult = {
      content = content;
      seoTags = seoTags;
      category = category;
      keywords = keywords;
      readTimeMinutes = readTimeMinutes;
      summary = summary;
      suggestedTitle = suggestedTitle;
      confidenceScore = confidenceScore;
      timestamp = 0; // In production, use a proper timestamp
    };

    switch (analysisHistory.get(caller)) {
      case (?history) {
        analysisHistory.add(caller, history.concat([result]));
      };
      case (null) {
        analysisHistory.add(caller, [result]);
      };
    };
  };

  public query ({ caller }) func getHistory() : async [AnalysisResult] {
    if (not AccessControl.hasPermission(accessControlState, caller, #user)) {
      Runtime.trap("Unauthorized: You must be logged in to retrieve your analysis history");
    };
    switch (analysisHistory.get(caller)) {
      case (?history) { history };
      case (null) { [] };
    };
  };

  public shared ({ caller }) func estimateAnalysisConfidence(text : Text) : async Nat {
    if (not AccessControl.hasPermission(accessControlState, caller, #user)) {
      Runtime.trap("Unauthorized: Only authenticated users can analyze content");
    };
    if (text.size() == 0) {
      Runtime.trap("Text cannot be empty");
    };

    // Simple confidence estimation based on text length
    let baseScore = Nat.min(100, text.size() / 10);
    baseScore;
  };

  public query ({ caller }) func getMostConfidentAnalysis() : async ?AnalysisResult {
    if (not AccessControl.hasPermission(accessControlState, caller, #user)) {
      Runtime.trap("Unauthorized: You must be logged in to retrieve analysis results");
    };

    switch (analysisHistory.get(caller)) {
      case (null) { null };
      case (?history) {
        if (history.size() == 0) {
          return null;
        };

        var maxConfidence = 0;
        var bestResult : ?AnalysisResult = null;

        for (result in history.values()) {
          if (result.confidenceScore > maxConfidence) {
            maxConfidence := result.confidenceScore;
            bestResult := ?result;
          };
        };

        bestResult;
      };
    };
  };

  public query ({ caller }) func getAnalysisCount() : async Nat {
    if (not AccessControl.hasPermission(accessControlState, caller, #user)) {
      Runtime.trap("Unauthorized: You must be logged in to retrieve analysis count");
    };

    switch (analysisHistory.get(caller)) {
      case (null) { 0 };
      case (?history) { history.size() };
    };
  };

  // Admin function to get all users' analysis counts
  public query ({ caller }) func getAllUsersAnalysisCounts() : async [(Principal, Nat)] {
    if (not AccessControl.isAdmin(accessControlState, caller)) {
      Runtime.trap("Unauthorized: Only admins can view all users' data");
    };

    analysisHistory.entries().map(
      func((principal, history)) { (principal, history.size()) }
    ).toArray();
  };
};
