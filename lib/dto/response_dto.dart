class ResponseDto<T> {
  final T data;
  final String message;
  final bool status;
  final dynamic requestId;

  ResponseDto({
    required this.data,
    required this.message,
    required this.status,
    this.requestId,
  });

  factory ResponseDto.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    return ResponseDto(
      data: fromJsonT(json['data']),
      message: json['message'],
      status: json['status'],
      requestId: json['requestId'],
    );
  }
}
