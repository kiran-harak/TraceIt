import '../domain/lost_item_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  DummyLostItems
//  10 realistic SPIT campus lost item posts.
//  Replace with Firestore stream in Phase 2 — model shape is identical.
// ─────────────────────────────────────────────────────────────────────────────

abstract class DummyLostItems {
  DummyLostItems._();

  static final List<LostItem> all = [
    LostItem(
      id:             'lost_001',
      title:          'Black iPhone 14',
      description:
          'Lost my black iPhone 14 (128 GB) somewhere near the canteen or '
          'the library building. It has a dark green silicone case with a '
          'small SPIT sticker on the back. The phone is locked with Face ID. '
          'Please contact me if found — extremely important data on it.',
      category:       'Electronics',
      location:       'Canteen',
      dateLost:       DateTime.now().subtract(const Duration(hours: 3)),
      reporterName:   'Arjun Mehta',
      reporterAvatar: 'AM',
      lostStatus:     LostItemStatus.active,
      contactEmail:   'arjun.mehta@spit.ac.in',
      reward:         '₹500 reward',
    ),

    LostItem(
      id:             'lost_002',
      title:          'SPIT College ID Card',
      description:
          'Lost my college ID card (Roll No. 2023CE045) near the admin block '
          'or the classroom block staircase. The card has my photo and is '
          'inside a blue lanyard holder. Urgently needed for exam attendance.',
      category:       'ID / Cards',
      location:       'Admin Block',
      dateLost:       DateTime.now().subtract(const Duration(hours: 6)),
      reporterName:   'Priya Sharma',
      reporterAvatar: 'PS',
      lostStatus:     LostItemStatus.active,
      contactEmail:   'priya.sharma@spit.ac.in',
    ),

    LostItem(
      id:             'lost_003',
      title:          'Navy Blue Backpack',
      description:
          'Left my navy blue Wildcraft backpack under a bench near the lake '
          'area during the evening jog. It contains a laptop charger, two '
          'textbooks (Data Structures & OS), and a water bottle. Please '
          'return if found.',
      category:       'Bags',
      location:       'Lake Area',
      dateLost:       DateTime.now().subtract(const Duration(days: 1)),
      reporterName:   'Rohan Desai',
      reporterAvatar: 'RD',
      lostStatus:     LostItemStatus.active,
      contactEmail:   'rohan.desai@spit.ac.in',
      reward:         '₹200 reward',
    ),

    LostItem(
      id:             'lost_004',
      title:          'MacBook Pro Charger',
      description:
          'Lost my 67W USB-C MacBook Pro charger (white, with the braided '
          'cable). Last used it in Lab 301 on the 3rd floor of the classroom '
          'block. Has a small tape mark near the connector.',
      category:       'Electronics',
      location:       'Classroom Block',
      dateLost:       DateTime.now().subtract(const Duration(days: 2)),
      reporterName:   'Sneha Kulkarni',
      reporterAvatar: 'SK',
      lostStatus:     LostItemStatus.active,
      contactEmail:   'sneha.kulkarni@spit.ac.in',
    ),

    LostItem(
      id:             'lost_005',
      title:          'Bunch of 3 Keys',
      description:
          'Lost a bunch of 3 keys on a silver ring — includes a bike key '
          '(Honda Activa), a hostel room key, and a small locker key. '
          'Last seen near the parking lot around 2 PM.',
      category:       'Keys',
      location:       'Parking Lot',
      dateLost:       DateTime.now().subtract(const Duration(days: 1, hours: 4)),
      reporterName:   'Vikram Patil',
      reporterAvatar: 'VP',
      lostStatus:     LostItemStatus.active,
      contactEmail:   'vikram.patil@spit.ac.in',
      reward:         '₹300 reward',
    ),

    LostItem(
      id:             'lost_006',
      title:          'Engineering Drawing Instruments Box',
      description:
          'Lost my Staedtler drawing instruments box during ED lab in '
          'Workshop A. It is a grey metal tin with my name written in marker '
          'inside the lid: "Ananya Joshi, 2023ME012".',
      category:       'Stationery',
      location:       'Workshop',
      dateLost:       DateTime.now().subtract(const Duration(days: 3)),
      reporterName:   'Ananya Joshi',
      reporterAvatar: 'AJ',
      lostStatus:     LostItemStatus.resolved,
      contactEmail:   'ananya.joshi@spit.ac.in',
    ),

    LostItem(
      id:             'lost_007',
      title:          'Silver Chain Bracelet',
      description:
          'Lost a thin silver chain bracelet with a heart charm in the '
          'girls\' washroom near the library. It is a gift and has sentimental '
          'value. Please contact me if you find it.',
      category:       'Jewellery',
      location:       'Library',
      dateLost:       DateTime.now().subtract(const Duration(hours: 10)),
      reporterName:   'Riya Thakur',
      reporterAvatar: 'RT',
      lostStatus:     LostItemStatus.active,
      contactEmail:   'riya.thakur@spit.ac.in',
      reward:         '₹1000 reward',
    ),

    LostItem(
      id:             'lost_008',
      title:          'Blue Denim Jacket',
      description:
          'Left my light blue denim jacket (Size M, H&M brand) on a chair '
          'in the seminar hall after the workshop event. Has a small iron-on '
          'patch of a mountain on the left shoulder.',
      category:       'Clothing',
      location:       'Seminar Hall',
      dateLost:       DateTime.now().subtract(const Duration(days: 4)),
      reporterName:   'Kabir Nair',
      reporterAvatar: 'KN',
      lostStatus:     LostItemStatus.active,
      contactEmail:   'kabir.nair@spit.ac.in',
    ),

    LostItem(
      id:             'lost_009',
      title:          'Algorithms Textbook',
      description:
          'Lost my "Introduction to Algorithms" (CLRS, 3rd Edition) textbook '
          'somewhere between the library and the canteen. My name and roll '
          'number are written on the first page: Mihir Shah, 2022CE078.',
      category:       'Books',
      location:       'Library',
      dateLost:       DateTime.now().subtract(const Duration(days: 2, hours: 3)),
      reporterName:   'Mihir Shah',
      reporterAvatar: 'MS',
      lostStatus:     LostItemStatus.resolved,
      contactEmail:   'mihir.shah@spit.ac.in',
    ),

    LostItem(
      id:             'lost_010',
      title:          'Cricket Bat',
      description:
          'Missing my SS Ton cricket bat from the sports ground equipment '
          'shed. It is a full-size bat with red grip tape and my initials '
          '"SP" written near the handle in black marker.',
      category:       'Sports',
      location:       'Sports Ground',
      dateLost:       DateTime.now().subtract(const Duration(days: 5)),
      reporterName:   'Siddharth Pande',
      reporterAvatar: 'SP',
      lostStatus:     LostItemStatus.active,
      contactEmail:   'siddharth.pande@spit.ac.in',
    ),
  ];
}