class GamesController < ApplicationController
  def new
    @letters = (0...7).map { rand(65..90).chr }
    vowels = ["A", "E", "I", "O", "U"]
    3.times do 
       @letters.push(vowels.sample)
    end
    @letters.shuffle!
  end

  def score
    @letters = params[:letters]
    @array = @letters.split()
    @array_duplicate = @letters.split()
    @query = params[:query]
    @validated = valid_guess?(@query, @array_duplicate)

    if @validated then
      @dictionary_result = api_call(@query)["found"]
      if @dictionary_result then
        @result = "Well done! \"#{@query}\" is a real word"
      else 
        @result = "Sorry, but \"#{@query}\" is not in the dictionary"
      end
    else 
      @result = "Sorry, but \"#{@query}\" can't be built out of #{@letters}"
    end
  end
end

private

require 'open-uri'
require 'json'

# # 1: Validate the attempt: All letters must be contained in the grid, with no duplicates allowed
def valid_guess?(attempt, grid)
  guess = attempt.upcase.chars
  guess.each do |letter|
    if grid.include?(letter)
      grid.delete_at(grid.index(letter)) || grid.length
    else
      return false
    end
  end
  return true
end

def api_call(attempt)
  url = "https://dictionary.lewagon.com/#{attempt}"
  JSON.parse(URI.parse(url).read)
end
