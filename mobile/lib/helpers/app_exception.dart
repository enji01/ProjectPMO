/// Modul penanganan kesalahan HTTP REST API (pola Pertemuan 13).
class AppException implements Exception {
  final String? _message;
  final String _prefix;

  AppException([this._message, this._prefix = '']);

  @override
  String toString() {
    if (_message == null || _message.isEmpty) {
      return _prefix.trim();
    }
    return '$_prefix$_message';
  }
}

class FetchDataException extends AppException {
  FetchDataException([String? message])
      : super(message, 'Error During Communication: ');
}

class BadRequestException extends AppException {
  BadRequestException([String? message]) : super(message, 'Invalid Request: ');
}

class UnauthorisedException extends AppException {
  UnauthorisedException([String? message]) : super(message, 'Unauthorised: ');
}

class UnprocessableEntityException extends AppException {
  UnprocessableEntityException([String? message])
      : super(message, 'Unprocessable Entity: ');
}

class InvalidInputException extends AppException {
  InvalidInputException([String? message]) : super(message, 'Invalid Input: ');
}
