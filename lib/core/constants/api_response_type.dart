class Failure {
  final String errorMsg;

  Failure({required this.errorMsg});
}

class Success<T> {
  final T data;

  Success({required this.data});
}
 