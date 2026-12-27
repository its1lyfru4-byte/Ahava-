enum MaritalStatus {
  divorced,
  awaitingDivorce,
  widowed;

  String get label {
    switch (this) {
      case MaritalStatus.divorced:
        return 'Divorced';
      case MaritalStatus.awaitingDivorce:
        return 'Awaiting Divorce';
      case MaritalStatus.widowed:
        return 'Widowed';
    }
  }

  String get requiredDocumentLabel {
    switch (this) {
      case MaritalStatus.divorced:
        return 'Divorce Case / CNR Number (Final Decree)';
      case MaritalStatus.awaitingDivorce:
        return 'Pending Divorce Case / CNR Number';
      case MaritalStatus.widowed:
        return 'Spouse Death Certificate Number (CRS)';
    }
  }
}

class VerificationRecord {
  final bool emailOtpVerified;
  final bool aadhaarVerified;
  final String? aadhaarLast4; // NEVER store raw 12-digit Aadhaar number
  final bool selfieMatched;
  final int selfieMatchScore;
  final bool documentVerified;
  final String? documentReference; // eCourts CNR or CRS Death Cert No. (encrypted at rest)
  final String? issuingAuthority;

  const VerificationRecord({
    this.emailOtpVerified = false,
    this.aadhaarVerified = false,
    this.aadhaarLast4,
    this.selfieMatched = false,
    this.selfieMatchScore = 0,
    this.documentVerified = false,
    this.documentReference,
    this.issuingAuthority,
  });

  bool get isFullyVerified =>
      emailOtpVerified && aadhaarVerified && selfieMatched && documentVerified;
}

class MemberProfile {
  final String id;
  final String firstName;
  final int age;
  final String city;
  final String profession;
  final MaritalStatus status;
  final String childrenInfo;
  final String bio;
  final VerificationRecord verification;

  const MemberProfile({
    required this.id,
    required this.firstName,
    required this.age,
    required this.city,
    required this.profession,
    required this.status,
    required this.childrenInfo,
    required this.bio,
    required this.verification,
  });
}

const List<MemberProfile> sampleProfiles = [
  MemberProfile(
    id: 'p1',
    firstName: 'Ananya',
    age: 34,
    city: 'Chennai',
    profession: 'Pediatric Dentist',
    status: MaritalStatus.divorced,
    childrenInfo: '1 daughter (7 yrs)',
    bio: 'Quiet mornings with filter coffee and raising a joyful kid. Looking for someone kind and grounded.',
    verification: VerificationRecord(
      emailOtpVerified: true,
      aadhaarVerified: true,
      aadhaarLast4: '4821',
      selfieMatched: true,
      selfieMatchScore: 97,
      documentVerified: true,
      issuingAuthority: 'Family Court, Chennai',
    ),
  ),
  MemberProfile(
    id: 'p2',
    firstName: 'Karthik',
    age: 38,
    city: 'Bengaluru',
    profession: 'Cloud Architect',
    status: MaritalStatus.widowed,
    childrenInfo: 'No children',
    bio: 'Took time to heal and rebuild. Love classical music, cooking, and slow travel.',
    verification: VerificationRecord(
      emailOtpVerified: true,
      aadhaarVerified: true,
      aadhaarLast4: '7190',
      selfieMatched: true,
      selfieMatchScore: 96,
      documentVerified: true,
      issuingAuthority: 'CRS Municipality',
    ),
  ),
  MemberProfile(
    id: 'p3',
    firstName: 'Meera',
    age: 31,
    city: 'Coimbatore',
    profession: 'Textile Designer',
    status: MaritalStatus.awaitingDivorce,
    childrenInfo: 'No children',
    bio: 'In the final stage of a mutual consent divorce. Transparency matters from day one.',
    verification: VerificationRecord(
      emailOtpVerified: true,
      aadhaarVerified: true,
      aadhaarLast4: '2044',
      selfieMatched: true,
      selfieMatchScore: 98,
      documentVerified: true,
      issuingAuthority: 'Family Court, Coimbatore',
    ),
  ),
];
