class FaqModel {
  final String question;
  final String answer;

  FaqModel({required this.question, required this.answer});
}

final List<FaqModel> faqsList = [
  FaqModel(
    question: 'How do I start a live stream?',
    answer:
        'Tap the "Go live" item in the bottom navigation to open the live setup and begin broadcasting.',
  ),
  FaqModel(
    question: 'How do I apply to become a host?',
    answer:
        'Open the Host Application screen, fill in your details, upload clear CNIC front and back images, capture a selfie, accept the terms and submit the form.',
  ),
  FaqModel(
    question: 'What are the basic requirements to go live?',
    answer:
        'A stable internet connection and compliance with community guidelines are required; additional host verification requires CNIC and selfie upload via the Host Application screen.',
  ),
  FaqModel(
    question: 'How can I invite guests or start a PK/multi-guest session?',
    answer:
        'During a live session use the Invite controls (or the PK/Group battle invite flow) to send an invitation to other users; the streamer header and group selector handle invites.',
  ),
  FaqModel(
    question: 'How do I block or report a viewer?',
    answer:
        'Use the actions in the live comments or viewer profile (Block/Report). Reported users can also be reviewed in the blocked users screen.',
  ),
  FaqModel(
    question: 'How do I earn and view rewards (Beans / Diamonds)?',
    answer:
        'Viewers can send gifts that convert to beans/diamonds. Check your Wallet and Store screens to see beans/diamonds balances and available items.',
  ),
  FaqModel(
    question: 'How do I convert diamonds to beans or exchange rewards?',
    answer:
        'Open Wallet → Exchange Rewards (Convert screen) to convert between diamonds and beans using the provided conversion options.',
  ),
  FaqModel(
    question: 'Where can I see my transaction or payout history?',
    answer:
        'Go to Wallet → Transactions. The transactions screen shows withdrawal history and (when available) payout history.',
  ),
  FaqModel(
    question: 'How can I invite friends to the app?',
    answer:
        'Use the Invite Friends screen to share your referral code or link — it uses the system share sheet (share_plus) to send invites.',
  ),
  FaqModel(
    question: 'Can I record short videos in the app?',
    answer:
        'Yes — the short video feature includes camera provider utilities to start and stop video recording from the app.',
  ),
  FaqModel(
    question: 'How do I follow the app on social channels?',
    answer:
        'Open Follow Us from your profile to access the official social links provided by the app.',
  ),
  FaqModel(
    question: 'What are Levels and where do I find them?',
    answer:
        'Levels are shown in the Levels screen (accessible from your profile). The screen lists sending and receiving level information for users.',
  ),
  FaqModel(
    question: 'How do I report inappropriate moments or content?',
    answer:
        'Use the report option available on posts/moments or on guest seats during live streams; reported items are handled by the app’s moderation flow.',
  ),
];
