class Categories {
  Categories(
      {this.categoryId,
      this.categoryName,
      this.count,
      this.isSelectedCategory = false,});
  String? categoryName;
  String? categoryId;
  int? count;
  bool? isSelectedCategory = false;
}

class SubCategories {
  SubCategories(
      {this.subCategoryId,
      this.subCategoryName,
      this.count,
      this.isSelectedSubCategory = false,});
  String? subCategoryName;
  String? subCategoryId;
  int? count;
  bool? isSelectedSubCategory = false;
}

class SubCategoryItemsBasedOnCategory {
  SubCategoryItemsBasedOnCategory(
      {this.id,
      this.productId,
      this.subCategoryId,
      this.subCategoryName,
      this.categoryId,
      this.categoryName,
      this.productAddOn,
      this.productCondition,
      this.deviceId,
      this.code,
      this.name,
      this.tax,
      this.taxId,
      this.description,
      this.tableName,
      this.rate,
      this.isSelectedSubCategoryItem = false,});
  String? id;
  String? productId;
  String? categoryName;
  String? categoryId;
  String? subCategoryName;
  String? subCategoryId;
  String? code;
  String? name;
  String? description;
  String? rate;
  String? tax;
  String? taxId;
  String? productAddOn;
  String? productCondition;
  String? tableName;
  String? deviceId;
  bool? isSelectedSubCategoryItem = false;
}
