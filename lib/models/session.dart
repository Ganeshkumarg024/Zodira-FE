class Session {
  final String? sessionId;
  final String? accessToken;
  final String? userId;

  Session({
    this.sessionId,
    this.accessToken,
    this.userId,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    print('Session.fromJson - Input JSON: $json');
    return Session(
      sessionId: json['session_id'] as String? ?? json['sessionId'] as String?,
      accessToken:
          json['access_token'] as String? ?? json['accessToken'] as String?,
      userId: json['user_id'] as String? ??
          json['userId'] as String? ??
          json['uid'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'access_token': accessToken,
      'user_id': userId,
    };
  }
}
