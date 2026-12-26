import '../models/book_model.dart';

final List<String> mockCategories = [
  'الكل',
  'روايات',
  'التاريخ',
  'علوم وتكنولوجيا',
  'أدب عربي',
  'فلسفة',
  'كتب أطفال',
];

final List<BookModel> mockBooks = [
  BookModel(
    id: '1',
    title: 'أطياف المدينة',
    author: 'أحمد خالد',
    category: 'أدب عربي',
    price: 15.0,
    availableQuantity: 4,
    rating: 4.8,
    description:
        'رواية أدبية تستعرض تحولات الحياة الاجتماعية في مدينة قديمة بأسلوب مشوق وعميق.',
    coverUrl: 'https://placehold.co/300x450/e2e8f0/1B4D3E?text=Book+1',
  ),
  BookModel(
    id: '2',
    title: 'تاريخ الفكر العربي',
    author: 'د. سارة المنصور',
    category: 'التاريخ',
    price: 20.0,
    availableQuantity: 0,
    rating: 4.9,
    description:
        'دراسة تاريخية شاملة ترصد أبرز المحطات الفكرية والفلسفية في الحضارة العربية.',
    coverUrl: 'https://placehold.co/300x450/f3e8d2/1B4D3E?text=Book+2',
  ),
  BookModel(
    id: '3',
    title: 'دروب النور',
    author: 'يوسف العلي',
    category: 'روايات',
    price: 12.0,
    availableQuantity: 7,
    rating: 4.7,
    description: 'قصة ملهمة عن رحلة البحث عن الذات وسط تحديات الحياة اليومية.',
    coverUrl: 'https://placehold.co/300x450/d1e7dd/1B4D3E?text=Book+3',
  ),
  BookModel(
    id: '4',
    title: 'حكايات المساء',
    author: 'مريم سعيد',
    category: 'روايات',
    price: 10.0,
    availableQuantity: 3,
    rating: 4.6,
    description:
        'مجموعة قصصية قصيرة تجمع بين الدفء الإنساني والتأمل في تفاصيل الحياة.',
    coverUrl: 'https://placehold.co/300x450/2c3e50/FFFFFF?text=Book+4',
  ),
];
