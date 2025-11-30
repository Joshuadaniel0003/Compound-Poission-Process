library(shiny)
library(ggplot2)
library(dplyr)

# --- SHINY UI ---
ui <- fluidPage(
  titlePanel("Compound Poisson Process: Exponential Jumps"),
  
  sidebarLayout(
    sidebarPanel(
      h3("Process Parameters"),
      
      sliderInput("lambda", "Arrival Rate (λ):",
                  min = 0.1, max = 5, value = 1.0, step = 0.1),
      
      sliderInput("mu", "Jump Size Rate (μ):",
                  min = 0.1, max = 5, value = 0.5, step = 0.1),
      
      sliderInput("time_t", "Time Horizon (t):",
                  min = 1, max = 100, value = 10, step = 1),
      
      numericInput("n_sims", "Number of Simulations:",
                   value = 10000, min = 1000, max = 50000, step = 1000),
      
      hr(),
      h4("Theoretical Summary"),
      textOutput("mean_out"),
      textOutput("variance_out")
    ),
    
    mainPanel(
      h3("Simulated Distribution of S(t)"),
      plotOutput("dist_plot")
    )
  )
)

# --- SHINY SERVER ---
server <- function(input, output) {
  
  # Function to simulate one path of S(t)
  simulate_S <- function(t, lambda, mu) {
    # 1. Draw number of arrivals N(t) ~ Poisson(lambda * t)
    N <- rpois(1, lambda * t)
    
    # 2. Draw N i.i.d. jump sizes X_i ~ Exponential(mu)
    if (N == 0) {
      return(0)
    } else {
      X <- rexp(N, rate = mu)
      # 3. Calculate S(t) = sum(X_i)
      return(sum(X))
    }
  }
  
  # Reactive expression for the simulation results
  simulated_data <- reactive({
    # Ensure parameters are available
    req(input$lambda, input$mu, input$time_t, input$n_sims)
    
    # Run N_sims simulations
    S_t_values <- replicate(input$n_sims, 
                            simulate_S(input$time_t, input$lambda, input$mu))
    
    data.frame(S_t = S_t_values)
  })
  
  # Output for the theoretical mean
  output$mean_out <- renderText({
    mu <- input$mu
    lambda <- input$lambda
    t <- input$time_t
    E_St <- (lambda * t) / mu
    paste("E[S(t)] =", round(E_St, 2))
  })
  
  # Output for the theoretical variance
  output$variance_out <- renderText({
    mu <- input$mu
    lambda <- input$lambda
    t <- input$time_t
    Var_St <- (2 * lambda * t) / (mu^2)
    paste("Var[S(t)] =", round(Var_St, 2))
  })
  
  # Plotting the histogram
  output$dist_plot <- renderPlot({
    data <- simulated_data()
    E_St <- (input$lambda * input$time_t) / input$mu
    
    ggplot(data, aes(x = S_t)) +
      geom_histogram(aes(y = after_stat(density)), bins = 50, fill = "skyblue", color = "darkblue") +
      geom_density(color = "red", linewidth = 1) +
      geom_vline(xintercept = E_St, color = "red", linetype = "dashed", linewidth = 1) +
      labs(
        title = paste("Distribution of S(t) at t =", input$time_t),
        subtitle = paste0("λ = ", input$lambda, ", μ = ", input$mu, ", N_sims = ", input$n_sims),
        x = "Value of S(t)",
        y = "Density"
      ) +
      theme_minimal() +
      theme(plot.title = element_text(hjust = 0.5, face = "bold"))
  })
}

# --- RUN APP ---
# To run the app, save the code above as app.R and run:
shinyApp(ui = ui, server = server)