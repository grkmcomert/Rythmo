import 'course.dart';
import 'state.dart';
import 'usage.dart';

/// Ders adımları: dersin yoldaki yeri gönderilir; yıldız, doğru ve yanlış sayısı gönderilmez.
/// Alıştırmalar yolda olmadığı için ölçülmez.
void logLessonStart(Lesson l) {
  if (kAllLessons.contains(l)) Usage.i.log('lesson_start', _where(l));
}

/// Ders ilk kez bittiğinde çağrılır; bölümün son dersiyse bölüm de bitmiş sayılır.
void logLessonDone(Lesson l) {
  if (!kAllLessons.contains(l)) return;
  Usage.i.log('lesson_done', _where(l));
  final unit = unitOf(l);
  if (unit.lessons.every((x) => Progress.i.isDone(x.id))) {
    Usage.i.log('unit_done', {'unit': kUnits.indexOf(unit) + 1});
  }
}

Map<String, Object> _where(Lesson l) => {
      'lesson': l.id,
      'unit': kUnits.indexOf(unitOf(l)) + 1,
      'step': kAllLessons.indexOf(l) + 1,
    };
