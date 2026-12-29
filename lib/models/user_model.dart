class UserModel {
  const UserModel({required this.id, required this.nama, required this.email});
  final int id;
  final String nama;
  final String email;
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: int.tryParse('${json['id']}') ?? 0,
    nama: '${json['nama'] ?? ''}',
    email: '${json['email'] ?? ''}',
  );
  Map<String, dynamic> toJson() => {'id': id, 'nama': nama, 'email': email};
}
