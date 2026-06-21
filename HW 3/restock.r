library(dplyr)

cols = c(
  "out.electricity.ev_charging.energy_consumption..kwh",
  "out.electricity.net.energy_consumption..kwh",
  "out.electricity.total.energy_consumption..kwh",
  "out.qoi.electricity.maximum_daily_peak_summer..kw",
  "out.qoi.electricity.maximum_daily_peak_winter..kw" 
)

MI_counties <- c(
  'Alger County',
  'Baraga County',
  'Delta County', 
  'Dickinson County',
  'Gogebic County',
  'Houghton County',
  'Iron County',
  'Keweenaw County',
  'Marquette County',
  'Menominee County',
  'Ontonagon County')

WI_counties <- c(
  'Adams County',
  'Brown County',
  'Calumet County',
  'Columbia County',
  'Dane County',
  'Dodge County',
  'Door County',
  'Florence County',
  'Fond du Lac County',
  'Forest County',
  'Green County',
  'Green Lake County',
  'Juneau County', 
  'Kewaunee County',
  'Langlade County',
  'Lincoln County',
  'Manitowoc County',
  'Marathon County',
  'Marinette County',
  'Marquette County',
  'Menominee County',
  'Oconto County',
  'Oneida County',
  'Outagamie County',
  'Portage County',
  'Rock County',
  'Shawano County',
  'Vilas County',
  'Waupaca County',
  'Waushara County',
  'Winnebago County',
  'Wood County'
)

MI <- (read.csv('~/Downloads/MI_upgrade0(1).csv', header = TRUE) %>%
  filter(in.county_name %in% MI_counties) %>%
  select(grep("^in.", names(.)), cols) 
)

WI <- (read.csv('~/Downloads/WI_buildingstock.csv', header = TRUE) %>%
  filter(in.county_name %in% WI_counties) %>%
  select(grep("^in.", names(.)), cols) 
)

MROE <- bind_rows(MI, WI)

counties <- MROE %>%
  group_by(in.state, in.county_name) %>%
  summarize(sum = across(all_of(cols), sum))
  

ev_average_energy_consumption <- MROE %>% 
  select(out.electricity.ev_charging.energy_consumption..kwh) %>%
  filter_out(near(out.electricity.ev_charging.energy_consumption..kwh, 0)) %>% 
  colMeans

results <- MROE %>% 
  summarize(sum = across(all_of(cols), sum)) %>%
  mutate(ev_average_energy_consumption = ev_average_energy_consumption) %>%
  View


write.csv(MROE, '~/Downloads/MROE.csv', sep = ',')

