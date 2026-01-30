class OnboardingData {
  final String title;
  final String subtitle;
  final String image;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.image,
  });
}

List<OnboardingData> onboardingData = [
  OnboardingData(
    title: "Stay Fit Easily",
    subtitle: "Follow guided workout plans designed for all fitness levels.Stay consistent, motivated, and achieve your fitness goals at your own pace.",
    image: "assets/lottie/Yoga.json",
  ),
  OnboardingData(
    title: "AI Diet Planner",
    subtitle: "Get smart, personalized meal plans based on your goals, preferences, and lifestyle.Eating healthy has never been this simple.",
    image: "assets/lottie/Healthyfood.json",
  ),
  OnboardingData(
    title: "Track Your Health",
    subtitle: "Keep all your health information organized in one place.Track steps, sleep, water intake, vitals, and daily progress effortlessly.",
    image: "assets/lottie/doctoranimation.json",
  ),
];
