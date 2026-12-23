import 'package:jahitko/data/models/clothing_model.dart';

const dummyCatalog = <ClothingModel>[
  ClothingModel(
    id: 1,
    name: 'Atasan Batik Custom',
    category: 'Atasan Batik',
    description: 'Jahitan rapi dengan motif batik pilihan.',
    price: 90000,
    isPopular: true,
    imageLabel: 'BATIK',
  ),

  ClothingModel(
    id: 2,
    name: 'Atasan Kebaya Custom',
    category: 'Atasan Kebaya',
    description: 'Model kebaya modern dan elegan.',
    price: 100000,
    isPopular: true,
    imageLabel: 'KEBAYA',
  ),

  ClothingModel(
    id: 3,
    name: 'Satu Set Batik Solo',
    category: 'Satu Set Batik',
    description: 'Atasan dan bawahan dengan kain batik.',
    price: 120000,
    isPopular: false,
    imageLabel: 'BATIK SET',
  ),

  ClothingModel(
    id: 4,
    name: 'Satu Set Kebaya Wisuda',
    category: 'Satu Set Kebaya',
    description: 'Kebaya wisuda dengan detail pilihan.',
    price: 140000,
    isPopular: false,
    imageLabel: 'KEBAYA SET',
  ),
];
