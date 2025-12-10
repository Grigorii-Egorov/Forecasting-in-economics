#Add essentia packages
library(readxl)
library(openxlsx)
library(writexl)
library(corrplot)
library(dplyr)
library(tidyr)
library(ggplot2)
library(lmtest)
library(stargazer)
library(EnvStats)
library(RColorBrewer)
library(reshape2)
library(FinCal)
library(FinancialMath)
library(pander)
library(car)
library(lubridate)
library(readr)
library(strucchange)


#Data
inflation_rate <- read_csv("/Users/grigoriiegorov/Library/Mobile Documents/com~apple~CloudDocs/HSE/Forecasting in Economics/Crypto/united-states-inflation-rate-full.csv")
  colnames(inflation_rate)
  inflation_rate <- inflation_rate %>%
    arrange(Date) %>%  # Ensure data is in correct time order
    mutate(across(c("GDP (Billions of US $)", "Per Capita (US $)"), ~ na.approx(., na.rm = FALSE)))
  inflation_rate <- inflation_rate %>%
     drop_na("GDP (Billions of US $)", "Per Capita (US $)")
  inflation_rate$Date <- as.Date(inflation_rate$Date)

fed_funds <- read.csv('/Users/grigoriiegorov/Library/Mobile Documents/com~apple~CloudDocs/HSE/Forecasting in Economics/Crypto/fed-funds-rate-full.csv')
  fed_funds$Date <- as.Date(fed_funds$Date)

median_hiusehold_income_yearly <- read.csv('/Users/grigoriiegorov/Library/Mobile Documents/com~apple~CloudDocs/HSE/Forecasting in Economics/Crypto/median-household-income-full.csv')
    median_hiusehold_income_yearly <- median_hiusehold_income_yearly %>%
    arrange(Date) %>%  # Ensure data is in correct time order
    mutate(across(c(household_income), ~ na.approx(., na.rm = FALSE)))
  median_hiusehold_income_yearly$Date <- as.Date(median_hiusehold_income_yearly$Date)


average_salary_monthly <- read.csv('/Users/grigoriiegorov/Library/Mobile Documents/com~apple~CloudDocs/HSE/Forecasting in Economics/Crypto/Full_Date_Salary_Data.csv')
  average_salary_monthly$Date <- as.Date(average_salary_monthly$Date)
  rm(average_salary_monthly$X)
  average_salary_monthly <- average_salary_monthly %>%
  arrange(Date) %>%  # Ensure data is in correct time order
  mutate(across(c(Salary_monthly), ~ na.approx(., na.rm = FALSE)))
average_salary_monthly <- average_salary_monthly %>%
  select(-X)
  
vertcoin <- read_csv("~/Library/Mobile Documents/com~apple~CloudDocs/HSE/Forecasting in Economics/Crypto/vertcoin.csv", 
                  col_types = cols(Date = col_date(format = "%d/%m/%Y")))
  vertcoin$Date <- as.Date(vertcoin$Date)


bitcoin <- read_csv("~/Library/Mobile Documents/com~apple~CloudDocs/HSE/Forecasting in Economics/Crypto/bitcoin.csv", 
                    col_types = cols(Date = col_date(format = "%d/%m/%Y")))
bitcoin$Date <- as.Date(bitcoin$Date)


augur <- read.xlsx('/Users/grigoriiegorov/Library/Mobile Documents/com~apple~CloudDocs/HSE/Forecasting in Economics/Crypto/augur.xlsx', detectDates = TRUE)
augur$Date <- as.Date(augur$Date)







coin_price <- inner_join(bitcoin, augur, by = 'Date')
coin_price <- inner_join(coin_price, vertcoin, by='Date')
coin_price

df <- inner_join(coin_price, average_salary_monthly, by = 'Date')
df <- inner_join(df,fed_funds, by = 'Date')
df <- inner_join(df,inflation_rate, by = 'Date')
df <- inner_join(df,median_hiusehold_income_yearly, by = 'Date')
df

# Correlation
coin_price_cor <- coin_price %>%
  select(aug_Close, ver_Close, bit_Close)
coin_price_corr <- cor(coin_price_cor)
corrplot(coin_price_corr, method = 'number')  
  

df$Time_Trend <- 1:nrow(df)

df_model <- df %>%
  select(-bit_Open, -bit_High, -bit_Low, -bit_Volume, -bit_MarketCap, 
         -ver_Open, -ver_High, -ver_Low, -ver_Volume, -ver_MarketCap,
         -aug_Open, -aug_High, -aug_Low, -aug_Volume, -aug_MarketCap,
         -Time_Trend)


# Model Bitcoin
model_bit <- lm(bit_Close ~ Salary_monthly+fed_funds+`GDP (Billions of US $)`+`Per Capita (US $)` + household_income+ Date,df_model)
summary(model_bit)
anova(model_bit)

model_bit_extended <- lm(bit_Close ~ ., df_model)
summary(model_bit_extended)
anova(model_bit_extended)

# Model Vertcoin
model_ver <- lm(ver_Close ~ Salary_monthly+fed_funds+`GDP (Billions of US $)`+`Per Capita (US $)` + household_income+ Date,df_model)
summary(model_ver)
anova(model_ver)

model_ver_extended <- lm(ver_Close ~ ., df_model)
summary(model_ver_extended)
anova(model_ver_extended)


# Model Augur BETTER
model_aug <- lm(aug_Close ~ Salary_monthly+fed_funds+`GDP (Billions of US $)`+`Per Capita (US $)` + household_income+ Date,df_model)
summary(model_aug)
anova(model_aug)

model_aug_extended <- lm(aug_Close ~ ., df_model)
summary(model_aug_extended)
anova(model_aug_extended)

vif(model_aug)
vif(model_aug_extended)

df_model_T <- df_model %>%
  select(-`GDP (Billions of US $)`)
df_model_T$per_capita <- df_model_T$`Per Capita (US $)`
df_model_T <- df_model_T %>%
  select(-`Per Capita (US $)`, -ver_Close, -fed_funds)
df_model_T
model_T <- lm(log(aug_Close) ~ ., df_model_T)
summary(model_T)
anova(model_T)
vif(model_T)
par(mfrow = c(2, 2))
plot(model_T)
par(mfrow = c(1, 1))
resettest(model_T)
dwtest(model_T)
bptest(model_T)


-----------------------------------












# Check if we could use it. All are significant <- use this model
coeftest(model_3, vcov = NeweyWest(model_3, lag = 5, prewhite = TRUE))

model_2 <- lm(aug_Close ~ Date + bit_Close + fed_funds + household_income + Salary_monthly, df_model)
summary(model_2)
anova(model_2)

model_2n <- lm(aug_Close ~ Date + bit_Close + fed_funds, df_model)
summary(model_2n)
anova(model_2n)

resettest(model_2n)

par(mfrow = c(2, 2))
plot(model_2n)
par(mfrow = c(1, 1))
bptest(model_2n)
plot(df_model$Time_Trend, residuals(model_2n), main = "Residuals vs Time", xlab = "Time Trend", ylab = "Residuals")
abline(h = 0, col = "red", lwd = 2)


model_3 <- lm(aug_Close ~  fed_funds + household_income, df_model)
summary(model_3)
anova(model_3)
vif(model_3)
par(mfrow = c(2, 2))
plot(model_3)
par(mfrow = c(1, 1))
resettest(model_3)

# Check if we could use it. All are significant <- use this model
coeftest(model_3, vcov = NeweyWest(model_3, lag = 5, prewhite = TRUE))







# Other things for fixing
# Define a break point (e.g., year 2015)
break_point <- which(df_model$Date == 2016)

# Run Chow test
chow_test <- sctest(model_3, type = "Chow", point = break_point)
chow_test

bptest(model_3)
coeftest(model_3, vcov = vcovHC(model_3, type = "HC3"))
dwtest(model_3)

model_3x <- lm(log(aug_Close) ~ fed_funds + household_income, df_model)
summary(model_3x)
anova(model_3x)
vif(model_3x)
par(mfrow = c(2, 2))
plot(model_3x)
par(mfrow = c(1, 1))
resettest(model_3x)


influence_points <- cooks.distance(model_3x) > (4 / nrow(df_model))
df_model_clean <- df_model[!influence_points, ]

model_3xs <- lm(log(aug_Close) ~ fed_funds + household_income + bit_Close, data = df_model_clean)
model_3xs <- lm(log(aug_Close) ~ fed_funds + household_income, data = df_model_clean)
model_3xs <- lm(log(aug_Close) ~ fed_funds + household_income + Date, data = df_model_clean)
model_3xs <- lm(log(aug_Close) ~ fed_funds + household_income + Salary_monthly+Date, data = df_model_clean)

summary(model_3xs)
anova(model_3xs)
vif(model_3xs)
par(mfrow = c(2, 2))
plot(model_3xs)
par(mfrow = c(1, 1))
bptest(model_3xs)
dwtest(model_3xs)

# Apply HAC robust standard errors
coeftest(model_3xs, vcov = NeweyWest(model_3xs, lag = 5, prewhite = TRUE))


# Define weights as the inverse of absolute residuals
weights <- 1 / abs(residuals(model_3))

# Re-estimate model using WLS
model_wls <- lm(log(aug_Close) ~ fed_funds + household_income + bit_Close, data = df_model, weights = weights)

summary(model_wls)
bptest(model_wls)

par(mfrow = c(2, 2))
plot(model_wls)
par(mfrow = c(1, 1))

