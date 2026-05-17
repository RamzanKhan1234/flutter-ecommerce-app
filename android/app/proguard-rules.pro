# Stripe keep rules
-keep class com.stripe.** { *; }
-dontwarn com.stripe.**

# Stripe push provisioning
-keep class com.reactnativestripesdk.** { *; }
-dontwarn com.reactnativestripesdk.**
