import 'formatters.dart';

const int kStepLogRetentionDays = 90;

String retentionCutoffKey(DateTime now, int days) =>
    dateKey(addDays(dateOnly(now), -(days - 1)));