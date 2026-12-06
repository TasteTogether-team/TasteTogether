/// Help and support ka aik sawal aur jawab (sirf UI, is ki API nahi)
class FaqModel {
  const FaqModel({
    required this.id,
    required this.question,
    required this.answer,
  });

  final int id;
  final String question;
  final String answer;
}
