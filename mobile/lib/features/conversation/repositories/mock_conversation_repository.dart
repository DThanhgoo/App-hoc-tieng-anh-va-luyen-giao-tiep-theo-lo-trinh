import '../../../core/network/api_exception.dart';
import '../models/scenario_models.dart';
import 'conversation_repository.dart';

/// Explicit dev/test mock repository for CV-01 and CV-02.
///
/// Only activated via explicit dev flag (`USE_MOCK_CONVERSATION=true`) or tests.
/// Never used as a silent fallback when real backend API calls fail.
class MockConversationRepository implements ConversationRepository {
  final List<ScenarioDetail> _scenarios;
  final Set<int> completedScenarioIds = {};
  final ApiException? errorToThrow;

  MockConversationRepository({
    List<ScenarioDetail>? scenarios,
    this.errorToThrow,
  }) : _scenarios = scenarios ?? _defaultMockScenarios;

  @override
  Future<List<ScenarioSummary>> getScenarios({String? level}) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final normalizedLevel = level?.trim().toUpperCase();
    final filtered = (normalizedLevel != null && normalizedLevel.isNotEmpty)
        ? _scenarios.where((s) => s.level.toUpperCase() == normalizedLevel)
        : _scenarios;

    return filtered
        .map(
          (s) => ScenarioSummary(
            id: s.id,
            title: s.title,
            level: s.level,
            description: s.description,
          ),
        )
        .toList();
  }

  @override
  Future<ScenarioDetail> getScenarioDetail(int scenarioId) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    for (final scenario in _scenarios) {
      if (scenario.id == scenarioId) {
        return scenario;
      }
    }
    throw const ApiException(
      statusCode: 404,
      code: 'NOT_FOUND',
      message: 'Không tìm thấy kịch bản giao tiếp này.',
    );
  }

  @override
  Future<ScenarioCompletionResult> completeScenario(int scenarioId) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    completedScenarioIds.add(scenarioId);
    return const ScenarioCompletionResult(completed: true);
  }

  static const List<ScenarioDetail> _defaultMockScenarios = [
    ScenarioDetail(
      id: 1,
      title: 'Self-Introduction at Class',
      level: 'A1',
      description: 'Làm quen với bạn học mới và giới thiệu thông tin cơ bản.',
      steps: [
        ScenarioStep(
          id: 101,
          orderIndex: 1,
          partnerText: 'Hi! Welcome to our English class. What is your name?',
          hints: ['Chào lại và giới thiệu tên của bạn.'],
          expectedResponses: [
            'Hi! My name is Minh. Nice to meet you.',
            'Hello! I am Linh.',
          ],
        ),
        ScenarioStep(
          id: 102,
          orderIndex: 2,
          partnerText: 'Nice to meet you! Where are you from?',
          hints: ['Nói quê quán hoặc thành phố bạn đang sống.'],
          expectedResponses: [
            'I am from Ho Chi Minh City.',
            'I live in Da Nang, Vietnam.',
          ],
        ),
        ScenarioStep(
          id: 103,
          orderIndex: 3,
          partnerText:
              'That sounds great! What do you like to do in your free time?',
          hints: ['Chia sẻ một sở thích đơn giản như nghe nhạc hoặc đọc sách.'],
          expectedResponses: [
            'I like listening to music and reading books.',
            'In my free time, I play football with my friends.',
          ],
        ),
      ],
    ),
    ScenarioDetail(
      id: 2,
      title: 'At the Coffee Shop',
      level: 'A2',
      description: 'Gọi đồ uống, chọn dùng tại quán hay mang đi và thanh toán.',
      steps: [
        ScenarioStep(
          id: 201,
          orderIndex: 1,
          partnerText: 'Good morning! What can I get for you today?',
          hints: [
            'Chào nhân viên và gọi một món đồ uống bằng "Could I have..."',
          ],
          expectedResponses: [
            'Hi! Could I have a medium iced latte, please?',
            'Good morning! I would like a hot green tea, please.',
          ],
        ),
        ScenarioStep(
          id: 202,
          orderIndex: 2,
          partnerText: 'Sure! Would you like it for here or to take away?',
          hints: [
            'Trả lời dùng tại quán hoặc mang đi và hỏi có thanh toán bằng thẻ không.',
          ],
          expectedResponses: [
            'To take away, please. Also, can I pay by card?',
            'For here, please. Do you accept card payment?',
          ],
        ),
        ScenarioStep(
          id: 203,
          orderIndex: 3,
          partnerText: 'Yes, we accept cards. That will be 45,000 VND. Would you like anything else?',
          hints: [
            'Cảm ơn và nói bạn không gọi thêm món hoặc hỏi mật khẩu Wi-Fi.',
          ],
          expectedResponses: [
            'No, thank you. Here is my card.',
            'That is all, thanks. Could I have the Wi-Fi password?',
          ],
        ),
        ScenarioStep(
          id: 204,
          orderIndex: 4,
          partnerText: 'Thank you! Your drink will be ready in a few minutes. Have a nice day!',
          hints: ['Cảm ơn và chúc nhân viên một ngày tốt lành.'],
          expectedResponses: [
            'Thank you very much! Have a nice day too.',
            'Thanks! You too.',
          ],
        ),
      ],
    ),
    ScenarioDetail(
      id: 3,
      title: 'Hotel Check-in',
      level: 'B1',
      description:
          'Nhận phòng khách sạn, xác nhận đặt phòng và hỏi giờ ăn sáng.',
      steps: [
        ScenarioStep(
          id: 301,
          orderIndex: 1,
          partnerText:
              'Good afternoon! Welcome to Sunrise Hotel. How may I help you?',
          hints: ['Thông báo bạn đã đặt phòng trước và nêu tên đặt phòng.'],
          expectedResponses: [
            'Good afternoon. I have a reservation under the name Duc Vo.',
            'Hello, I would like to check in. I booked a single room online.',
          ],
        ),
        ScenarioStep(
          id: 302,
          orderIndex: 2,
          partnerText: 'Thank you. May I see your passport or ID card to verify your booking?',
          hints: ['Đưa giấy tờ tùy thân và hỏi phòng của bạn ở tầng mấy.'],
          expectedResponses: [
            'Sure, here is my ID card. Which floor is my room on?',
            'Of course, here you go.',
          ],
        ),
        ScenarioStep(
          id: 303,
          orderIndex: 3,
          partnerText: 'Everything is confirmed. Here is your key card for room 504. Do you have any questions?',
          hints: ['Hỏi giờ phục vụ bữa sáng và mật khẩu Wi-Fi của khách sạn.'],
          expectedResponses: [
            'Yes, what time is breakfast served tomorrow morning?',
            'Could you tell me the Wi-Fi password and check-out time?',
          ],
        ),
      ],
    ),
  ];
}
