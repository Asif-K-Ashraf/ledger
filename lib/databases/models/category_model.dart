

class Category {
  final String imagePath;
  // final Widget page;
  final String titlename;

  Category(
      {required this.imagePath, 
      // required this.page,
       required this.titlename});
}

final List<Category> categories = [
  Category(
      imagePath: 'assets/images/cloths.png',
      // page: Cloths(),
      titlename: 'Cloths'),
  Category(
      imagePath: 'assets/images/cosmetics.png',
      // page: Cosmetics(),
      titlename: 'Cosmetics'),
  Category(
      imagePath: 'assets/images/electronics.png',
      // page: Electronics(),
      titlename: 'Electronics'),
  Category(
      imagePath: 'assets/images/furniture.png',
      // page: Furniture(),
      titlename: 'Furniture'),
  Category(
      imagePath: 'assets/images/gift.png',
      //  page: Gift(), 
       titlename: 'Gifts'),
  Category(
      imagePath: 'assets/images/jewelary.png',
      // page: Jewelary(),
      titlename: 'Jewellary'),
  Category(
      imagePath: 'assets/images/kids.png',
      //  page: Kids(), 
      titlename: 'Kids'),
  Category(
      imagePath: 'assets/images/kitchen.png',
      // page: Kitchen(),
      titlename: 'Kitchen'),
  Category(
      imagePath: 'assets/images/hardware.png',
      // page: Hardware(),
      titlename: 'Hardware'),
];
