# app/controllers/posts_controller.rb
class PostsController < ApplicationController
  def new
    # 診断フォーム表示
  end

  def create
    answers = params[:answers] || {}
    scores = {
      hygiene: question_score(answers, [1, 2, 3]),
      interpersonal: question_score(answers, [4, 5, 6, 9]),
      background: question_score(answers, [7, 8]),
      preference: question_score(answers, [10])
    }
    total_score = scores.values.sum

    result_type = calculate_result(total_score, scores[:hygiene])

    redirect_to post_path(
      result_type,
      hygiene_score: scores[:hygiene],
      interpersonal_score: scores[:interpersonal],
      background_score: scores[:background],
      preference_score: scores[:preference]
    )
  end

  def show
    @result_type = params[:id]
    set_score_breakdown

    set_meta_tags description: "わたしは「 #{@result_type} 」です",
                  og: {
                    title: "診断結果",
                    description: "わたしは「 #{@result_type} 」です",
                    image: ogp_image_url(@result_type), # 動的に生成されたOGP画像のURL
                    url: request.original_url
                  },
                  twitter: {
                    card: "summary_large_image",
                    image: ogp_image_url(@result_type)
                  }
  end

  private

  def question_score(answers, question_numbers)
    question_numbers.sum { |number| answers["q#{number}"].to_i }
  end

  def set_score_breakdown
    hygiene = score_param(:hygiene_score, 3, 15)
    interpersonal = score_param(:interpersonal_score, 4, 20)
    background = score_param(:background_score, 2, 10)
    preference = score_param(:preference_score, 1, 5)
    return if [hygiene, interpersonal, background, preference].any?(&:nil?)

    total = hygiene + interpersonal + background + preference
    return unless calculate_result(total, hygiene) == @result_type

    @overall_score = ((total - 10) * 100.0 / 40).round
    @score_axes = [
      { label: "衛生面", score: hygiene, max: 15, percentage: score_percentage(hygiene, 3, 15) },
      { label: "対人・気分の揺れ", score: interpersonal, max: 20, percentage: score_percentage(interpersonal, 4, 20) },
      { label: "こだわり度（参考値）", score: preference, max: 5, percentage: score_percentage(preference, 1, 5) }
    ]
    @distance_message = distance_message(@result_type, total, hygiene)
  end

  def score_param(name, minimum, maximum)
    value = params[name].to_s
    return unless /\A\d+\z/.match?(value)

    score = value.to_i
    score if score.between?(minimum, maximum)
  end

  def score_percentage(score, minimum, maximum)
    ((score - minimum) * 100.0 / (maximum - minimum)).round
  end

  def distance_message(result_type, total, hygiene)
    case result_type
    when "shuu_nani"
      "「臭なに」判定まで、衛生面あと#{12 - hygiene}点です。"
    when "normal"
      hygiene_gap = [12 - hygiene, 0].max
      if hygiene_gap.positive?
        "「臭なに」判定まで、合計あと#{40 - total}点・衛生面あと#{hygiene_gap}点です。"
      else
        "「臭なに」判定まで、合計あと#{40 - total}点です。"
      end
    when "bocchi", "kita_chan"
      "「ふつう」（合計25点以上）まであと#{25 - total}点です。"
    end
  end

  def ogp_image_url(result_type)
    images_ogp_url(text: result_type, host: request.host_with_port)
  end

  def calculate_result(total, hygiene)
    if total >= 40
      hygiene >= 12 ? "nioi_nani" : "shuu_nani"
    elsif total >= 25
      "normal"
    elsif total >= 15
      "bocchi"
    else
      "kita_chan"
    end
  end
end
