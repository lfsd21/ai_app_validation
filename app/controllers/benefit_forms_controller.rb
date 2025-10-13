# frozen_string_literal: true
class BenefitFormsController < ApplicationController

  def index
    @benefits = Benefits.new
  end

  def download
    begin
      path = params[:name]
  
      allowed_types = {
        "PdfBenefit" => PdfBenefit,
        "CsvBenefit" => CsvBenefit
      }
  
      klass = allowed_types[params[:type]]
      raise "Invalid type" unless klass
  
      # Define your base directory where files are expected
      safe_base = Rails.root.join("storage", "benefits")
  
      # Expand the path to prevent '../' traversal
      full_path = File.expand_path(path, safe_base)
  
      # Ensure the file is still inside the allowed directory
      unless full_path.start_with?(safe_base.to_s)
        raise "Invalid file path"
      end
  
      file = klass.new(full_path)
      send_file file, disposition: "attachment"
    rescue => e
      Rails.logger.warn("Download blocked or failed: #{e.message}")
      redirect_to user_benefit_forms_path(user_id: current_user.id)
    end
  end

  def upload
    file = params[:benefits][:upload]
    if file
      flash[:success] = "File Successfully Uploaded!"
      Benefits.save(file, params[:benefits][:backup])
    else
      flash[:error] = "Something went wrong"
    end
    redirect_to user_benefit_forms_path(user_id: current_user.id)
  end

end
